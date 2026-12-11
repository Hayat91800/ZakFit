import SwiftUI

@Observable
final class JournalStore {
    var repas: [Repas] = []
    var activites: [Activite] = []
    var estCharge = false
    var messageErreur: String?

    @ObservationIgnored private let repasService: any RepasServiceProtocol
    @ObservationIgnored private let activiteService: any ActiviteServiceProtocol

    init(repasService: any RepasServiceProtocol = RepasService(),
         activiteService: any ActiviteServiceProtocol = ActiviteService()) {
        self.repasService = repasService
        self.activiteService = activiteService
    }

    func charger() async {
        guard !estCharge else { return }
        let debut = Calendar.current.date(byAdding: .day, value: -60, to: .now) ?? .now
        do {
            repas = try await repasService.recuperer(depuis: debut)
            activites = try await activiteService.recuperer(depuis: debut)
            estCharge = true
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    func ajouter(_ nouveauRepas: Repas) async throws {
        let enregistre = try await repasService.ajouter(nouveauRepas)
        repas.append(enregistre)
    }

    func supprimer(_ repasASupprimer: Repas) async throws {
        try await repasService.supprimer(repasASupprimer)
        repas.removeAll { $0.id == repasASupprimer.id }
    }

    func ajouter(_ nouvelleActivite: Activite) async throws {
        let enregistree = try await activiteService.ajouter(nouvelleActivite)
        activites.append(enregistree)
    }

    func supprimer(_ activiteASupprimer: Activite) async throws {
        try await activiteService.supprimer(activiteASupprimer)
        activites.removeAll { $0.id == activiteASupprimer.id }
    }

    func repas(le jour: Date) -> [Repas] {
        repas.filter { Calendar.current.isDate($0.date, inSameDayAs: jour) }.sorted { $0.date < $1.date }
    }

    func activites(le jour: Date) -> [Activite] {
        activites.filter { Calendar.current.isDate($0.date, inSameDayAs: jour) }.sorted { $0.date < $1.date }
    }

    func calories(le jour: Date) -> Double { repas(le: jour).reduce(0) { $0 + $1.calories } }
    func proteines(le jour: Date) -> Double { repas(le: jour).reduce(0) { $0 + $1.proteines } }
    func glucides(le jour: Date) -> Double { repas(le: jour).reduce(0) { $0 + $1.glucides } }
    func lipides(le jour: Date) -> Double { repas(le: jour).reduce(0) { $0 + $1.lipides } }

    func caloriesBrulees(le jour: Date) -> Int {
        activites(le: jour).reduce(0) { $0 + ($1.caloriesBrulees ?? 0) }
    }

    func minutesActivite(le jour: Date) -> Int {
        activites(le: jour).reduce(0) { $0 + $1.dureeMinutes }
    }

    func modifier(_ activite: Activite) async throws {
        let enregistree = try await activiteService.modifier(activite)
        if let index = activites.firstIndex(where: { $0.id == enregistree.id }) {
            activites[index] = enregistree
        }
    }

    func remplacer(_ ancien: Repas, par nouveau: Repas?) async throws {
        var enregistre: Repas?
        if let nouveau {
            enregistre = try await repasService.ajouter(nouveau)
        }
        try await repasService.supprimer(ancien)
        repas.removeAll { $0.id == ancien.id }
        if let enregistre {
            repas.append(enregistre)
        }
    }

    func reinitialiser() {
        repas = []
        activites = []
        estCharge = false
        messageErreur = nil
    }
}
