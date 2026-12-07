import Vapor

enum ActiviteError: Error {

    case invalidID
    case noActivite
    case invalidType

}

extension ActiviteError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .invalidID, .invalidType: .badRequest
        case .noActivite: .notFound

        }

    }

    var reason: String {

        switch self {

        case .invalidID: "Identifiant d'activité invalide."
        case .noActivite: "Activité introuvable."
        case .invalidType: "Type d'activité inconnu (CARDIO, MUSCULATION, YOGA ou MARCHE)."

        }

    }

}
