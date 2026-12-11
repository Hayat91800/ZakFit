import Foundation

struct ObjectifService: ObjectifServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    /// L'API renvoie les objectifs du plus ancien au plus récent : le dernier est l'objectif courant.
    func recupererObjectifs() async throws -> [Objectif] {
        try await api.requete("GET", "/objectifs")
    }

    func enregistrer(_ objectif: Objectif) async throws -> Objectif {
        try await api.requete("POST", "/objectifs", corps: ObjectifPayload(objectif))
    }
}
