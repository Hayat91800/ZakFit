import Foundation

struct ActiviteService: ActiviteServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recuperer(depuis debut: Date) async throws -> [Activite] {
        try await api.requete("GET", "/activites", parametres: ["debut": APIClient.texte(debut)])
    }

    func ajouter(_ activite: Activite) async throws -> Activite {
        try await api.requete("POST", "/activites", corps: ActivitePayload(activite))
    }

    func supprimer(_ activite: Activite) async throws {
        try await api.requeteSansReponse("DELETE", "/activites/\(activite.id.uuidString)")
    }

    func modifier(_ activite: Activite) async throws -> Activite {
        try await api.requete("PUT", "/activites/\(activite.id.uuidString)", corps: ActivitePayload(activite))
    }
}
