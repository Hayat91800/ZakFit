import Vapor

enum RepasError: Error {

    case invalidID
    case noRepas
    case noAliment
    case duplicateAliment
    case noLigne
    case invalidQuantity

}

extension RepasError: AbortError {

    var status: HTTPResponseStatus {

        switch self {

        case .invalidID, .noAliment, .duplicateAliment, .invalidQuantity: .badRequest
        case .noRepas, .noLigne: .notFound

        }

    }

    var reason: String {

        switch self {

        case .invalidID: "Identifiant invalide."
        case .noRepas: "Repas introuvable."
        case .noAliment: "Un des aliments n'existe pas ou n'est pas accessible."
        case .duplicateAliment: "Un aliment ne peut apparaître qu'une fois dans un repas."
        case .noLigne: "Cet aliment n'est pas dans ce repas."
        case .invalidQuantity: "La quantité de chaque aliment doit être d'au moins 0,1 g."

        }

    }

}
