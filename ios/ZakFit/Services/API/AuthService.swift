import Foundation

/// Connexion et inscription auprès de l'API. Le token reçu est rangé dans le Keychain.
struct AuthService: AuthServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func connexion(email: String, motDePasse: String) async throws -> Utilisateur {
        do {
            let reponse: AuthReponse = try await api.requete(
                "POST", "/auth/connexion",
                corps: ConnexionPayload(email: email, motDePasse: motDePasse),
                authentifie: false
            )
            TokenStore.enregistrer(reponse.token)
            return reponse.utilisateur
        } catch let erreur as APIError {
            switch erreur {
            case .reseauIndisponible: throw AuthError.reseauIndisponible
            case .serveur(let statut, _) where statut == 401: throw AuthError.identifiantsInvalides
            default: throw erreur
            }
        }
    }

    func inscription(prenom: String, nom: String, email: String, motDePasse: String) async throws -> Utilisateur {
        do {
            let reponse: AuthReponse = try await api.requete(
                "POST", "/auth/inscription",
                corps: InscriptionPayload(prenom: prenom, nom: nom, email: email, motDePasse: motDePasse),
                authentifie: false
            )
            TokenStore.enregistrer(reponse.token)
            return reponse.utilisateur
        } catch let erreur as APIError {
            switch erreur {
            case .reseauIndisponible: throw AuthError.reseauIndisponible
            case .serveur(let statut, _) where statut == 409: throw AuthError.emailDejaUtilise
            default: throw erreur
            }
        }
    }
}
