import Vapor

enum NotificationError: Error {

    case invalidID
    case noNotification

}

extension NotificationError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .invalidID: .badRequest
        case .noNotification: .notFound

        }

    }

    var reason: String {

        switch self {

        case .invalidID: "Identifiant de notification invalide."
        case .noNotification: "Notification introuvable."

        }

    }

}
