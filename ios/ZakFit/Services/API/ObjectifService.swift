import Foundation

struct ObjectifService: ObjectifServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recupererObjectifs() async throws -> [Objectif] {
        try await api.requete("GET", "/objectifs")
    }

    func enregistrer(_ objectif: Objectif) async throws -> Objectif {
        try await api.requete("POST", "/objectifs", corps: ObjectifPayload(objectif))
    }
}
