import Foundation

enum TypeRappel: String, Codable, Sendable, CaseIterable {
    case entrainement = "ENTRAINEMENT"
    case poids = "POIDS"
    case messageMotivant = "MESSAGE_MOTIVANT"
    case messageEncouragement = "MESSAGE_ENCOURAGEMENT"
}
