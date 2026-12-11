import Foundation

@Observable
final class AjouterRepasViewModel {
    var type: TypeRepas
    var recherche = ""
    var resultats: [Aliment] = []
    var alimentChoisi: Aliment?
    var quantite = "100"
    var chargement = false
    var enCours = false
    var messageErreur: String?

    private let service: any AlimentServiceProtocol

    init(type: TypeRepas, service: any AlimentServiceProtocol = AlimentService()) {
        self.type = type
        self.service = service
    }

    func rechercher() async {
        try? await Task.sleep(for: .milliseconds(300))
        guard !Task.isCancelled else { return }
        chargement = true
        defer { chargement = false }
        do {
            resultats = try await service.rechercher(recherche.trimmingCharacters(in: .whitespaces))
            messageErreur = nil
        } catch {
            if !Task.isCancelled { messageErreur = error.localizedDescription }
        }
    }

    func ajouterAlimentCree(_ aliment: Aliment) {
        resultats.insert(aliment, at: 0)
        alimentChoisi = aliment
    }

    var quantiteGrammes: Double? { quantite.enNombre }

    var quantiteValide: Bool {
        guard let quantiteGrammes else { return false }
        return Validator.isQuantityValide(quantiteGrammes)
    }

    var ligne: LigneRepas? {
        guard let alimentChoisi, quantiteValide, let quantiteGrammes else { return nil }
        return LigneRepas(id: UUID(), aliment: alimentChoisi, quantiteGrammes: quantiteGrammes)
    }

    var peutAjouter: Bool { ligne != nil && !enCours }

    func ajouter(journal: JournalStore, jour: Date) async -> Bool {
        guard let ligne else { return false }
        enCours = true
        messageErreur = nil
        defer { enCours = false }
        let repas = Repas(id: UUID(), type: type, date: jour.avecHeureActuelle(), lignes: [ligne])
        do {
            try await journal.ajouter(repas)
            return true
        } catch {
            messageErreur = error.localizedDescription
            return false
        }
    }
}
