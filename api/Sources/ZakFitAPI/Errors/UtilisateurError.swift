import Vapor

enum UtilisateurError: Error {

    case noUtilisateur
    case takenEmail
    case failedLogin
    case wrongPassword
    case samePassword
    case noPreference

}

extension UtilisateurError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .noUtilisateur: .notFound
        case .takenEmail: .conflict
        case .failedLogin: .unauthorized
        case .wrongPassword, .samePassword, .noPreference: .badRequest

        }

    }

    var reason: String {

        switch self {

        case .noUtilisateur: "Utilisateur introuvable."
        case .takenEmail: "Un compte existe déjà avec cet email."
        case .failedLogin: "Email ou mot de passe incorrect."
        case .wrongPassword: "Le mot de passe actuel est incorrect."
        case .samePassword: "Le nouveau mot de passe doit être différent de l'ancien."
        case .noPreference: "Une des préférences alimentaires n'existe pas."

        }

    }

}
