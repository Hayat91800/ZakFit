import Foundation

struct RappelService: RappelServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recuperer() async throws -> [RappelParametre] {
        let reponses: [RappelReponse] = try await api.requete("GET", "/rappels")
        return reponses.map { $0.versRappel() }
    }

    func mettreAJour(_ rappel: RappelParametre) async throws -> RappelParametre {
        let reponse: RappelReponse = try await api.requete(
            "PUT", "/rappels/\(rappel.id.uuidString)",
            corps: RappelPayload(rappel)
        )
        return reponse.versRappel()
    }
}
