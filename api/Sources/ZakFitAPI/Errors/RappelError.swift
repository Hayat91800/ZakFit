import Vapor

enum RappelError: Error {

    case invalidID
    case noRappel

}

extension RappelError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .invalidID: .badRequest
        case .noRappel: .notFound

        }

    }

    var reason: String {

        switch self {

        case .invalidID: "Identifiant de rappel invalide."
        case .noRappel: "Rappel introuvable."

        }

    }

}
