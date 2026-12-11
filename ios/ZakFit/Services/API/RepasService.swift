import Foundation

struct RepasService: RepasServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recuperer(depuis debut: Date) async throws -> [Repas] {
        let reponses: [RepasReponse] = try await api.requete(
            "GET", "/repas",
            parametres: ["debut": APIClient.texte(debut)]
        )
        return reponses.map { $0.versRepas() }
    }

    func ajouter(_ repas: Repas) async throws -> Repas {
        let reponse: RepasReponse = try await api.requete("POST", "/repas", corps: RepasPayload(repas))
        return reponse.versRepas()
    }

    func supprimer(_ repas: Repas) async throws {
        try await api.requeteSansReponse("DELETE", "/repas/\(repas.id.uuidString)")
    }
}
