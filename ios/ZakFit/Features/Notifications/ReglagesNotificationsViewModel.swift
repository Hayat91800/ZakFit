import Foundation

@Observable
final class ReglagesNotificationsViewModel {
    var rappels: [RappelParametre] = []
    var chargement = false
    var messageErreur: String?

    private let service: any RappelServiceProtocol

    init(service: any RappelServiceProtocol = RappelService()) {
        self.service = service
    }

    func charger() async {
        guard rappels.isEmpty else { return }
        chargement = true
        defer { chargement = false }
        do {
            rappels = try await service.recuperer()
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    func rappel(_ type: TypeRappel) -> RappelParametre? {
        rappels.first { $0.type == type }
    }

    func estActif(_ type: TypeRappel) -> Bool {
        rappel(type)?.estActif ?? false
    }

    func definir(_ type: TypeRappel, actif: Bool) async {
        guard var modifie = rappel(type) else { return }
        modifie.estActif = actif
        await enregistrer(modifie)
    }

    func definirHeure(_ date: Date) async {
        guard var modifie = rappel(.poids) else { return }
        let composants = Calendar.current.dateComponents([.hour, .minute], from: date)
        modifie.heureRappel = String(format: "%02d:%02d", composants.hour ?? 8, composants.minute ?? 0)
        await enregistrer(modifie)
    }

    private func enregistrer(_ modifie: RappelParametre) async {
        guard let index = rappels.firstIndex(where: { $0.id == modifie.id }) else { return }
        let ancien = rappels[index]
        rappels[index] = modifie
        do {
            let enregistre = try await service.mettreAJour(modifie)
            if let retour = rappels.firstIndex(where: { $0.id == enregistre.id }) {
                rappels[retour] = enregistre
            }
            messageErreur = nil
        } catch {
            if let retour = rappels.firstIndex(where: { $0.id == ancien.id }) {
                rappels[retour] = ancien
            }
            messageErreur = error.localizedDescription
        }
    }

    static func date(depuis heure: String) -> Date {
        let parties = heure.split(separator: ":")
        let h = parties.first.flatMap { Int($0) } ?? 8
        let m = parties.count > 1 ? Int(parties[1]) ?? 0 : 0
        return Calendar.current.date(bySettingHour: h, minute: m, second: 0, of: .now) ?? .now
    }
}
