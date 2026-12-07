import Vapor

enum ObjectifError: Error {

    case noObjectif

}

extension ObjectifError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .noObjectif: .notFound

        }

    }

    var reason: String {

        switch self {

        case .noObjectif: "Aucun objectif défini."

        }

    }

}
