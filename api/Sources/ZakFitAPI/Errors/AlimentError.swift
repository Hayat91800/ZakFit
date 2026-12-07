import Vapor

enum AlimentError: Error {

    case invalidID
    case noAliment
    case usedInRepas

}

extension AlimentError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .invalidID: .badRequest
        case .noAliment: .notFound
        case .usedInRepas: .conflict

        }

    }

    var reason: String {

        switch self {

        case .invalidID: "Identifiant d'aliment invalide."
        case .noAliment: "Aliment introuvable."
        case .usedInRepas: "Impossible de supprimer cet aliment : il est utilisé dans un repas."

        }

    }

}
