import SwiftUI

@Observable
final class ObjectifStore {
    private(set) var objectifs: [Objectif] = []

    @ObservationIgnored private let service: any ObjectifServiceProtocol

    init(service: any ObjectifServiceProtocol = ObjectifService()) {
        self.service = service
    }

    var objectif: Objectif? { objectifs.last }

    func charger() async {
        guard objectifs.isEmpty else { return }
        objectifs = (try? await service.recupererObjectifs()) ?? []
    }

    func ajouter(_ objectif: Objectif) {
        objectifs.append(objectif)
    }

    var caloriesJournalieres: Int { objectif?.caloriesJournalieres ?? 2000 }

    func enregistrer(_ nouveau: Objectif) async throws {
        let enregistre = try await service.enregistrer(nouveau)
        objectifs.append(enregistre)
    }

    func reinitialiser() {
        objectifs = []
    }
}
