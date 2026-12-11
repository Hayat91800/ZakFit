
import Foundation

enum AuthError: LocalizedError {
    case identifiantsInvalides
    case emailDejaUtilise
    case reseauIndisponible

    var errorDescription: String? {
        switch self {
        case .identifiantsInvalides: "Email ou mot de passe incorrect."
        case .emailDejaUtilise: "Un compte existe déjà avec cet email."
        case .reseauIndisponible: "Connexion impossible. Vérifiez votre connexion internet."
        }
    }
}
