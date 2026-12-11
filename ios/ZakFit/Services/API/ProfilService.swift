import Foundation

struct ProfilService: ProfilServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recuperer() async throws -> Utilisateur {
        try await api.requete("GET", "/profil")
    }

    func mettreAJour(_ utilisateur: Utilisateur) async throws -> Utilisateur {
        try await api.requete("PUT", "/profil", corps: ProfilPayload(utilisateur))
    }

    func changerMotDePasse(actuel: String, nouveau: String) async throws {
        try await api.requeteSansReponse(
            "PATCH", "/profil/mot-de-passe",
            corps: MotDePassePayload(motDePasseActuel: actuel, nouveauMotDePasse: nouveau)
        )
    }
}
