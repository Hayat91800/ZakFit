import Foundation

enum TypeNotification: String, Codable, Sendable {
    case rappelEntrainement = "RAPPEL_ENTRAINEMENT"
    case rappelPoids = "RAPPEL_POIDS"
    case messageMotivant = "MESSAGE_MOTIVANT"
    case messageEncouragement = "MESSAGE_ENCOURAGEMENT"
}
