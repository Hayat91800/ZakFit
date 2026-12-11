import Foundation

enum APIError: LocalizedError {
    case reseauIndisponible
    case sessionExpiree
    case serveur(statut: Int, message: String)
    case reponseInvalide

    var statut: Int? {
        if case .serveur(let statut, _) = self { return statut }
        return nil
    }

    var errorDescription: String? {
        switch self {
        case .reseauIndisponible: "Connexion impossible. Vérifiez que l'API est lancée et votre connexion."
        case .sessionExpiree: "Votre session a expiré. Reconnectez-vous."
        case .serveur(_, let message): message
        case .reponseInvalide: "La réponse du serveur est illisible."
        }
    }
}
