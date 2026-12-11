//
//  TypeRappel.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

/// Type de rappel que l'utilisateur peut activer ou désactiver
/// (colonne `type_rappel` de la table `rappel_parametre`).
enum TypeRappel: String, Codable, CaseIterable, Identifiable {

    case entrainement         = "ENTRAINEMENT"
    case poids                = "POIDS"
    case messageMotivant      = "MESSAGE_MOTIVANT"
    case messageEncouragement = "MESSAGE_ENCOURAGEMENT"

    var id: String { rawValue }

    var libelle: String {
        switch self {
        case .entrainement:         return "Rappels d'entraînement"
        case .poids:                return "Rappel de pesée"
        case .messageMotivant:      return "Messages motivants"
        case .messageEncouragement: return "Messages d'encouragement"
        }
    }

    /// Phrase d'explication affichée sous chaque réglage.
    var description: String {
        switch self {
        case .entrainement:         return "Une alerte quand votre objectif hebdomadaire d'activité approche."
        case .poids:                return "Un rappel pour enregistrer votre poids."
        case .messageMotivant:      return "Bravo et félicitations quand vous atteignez vos objectifs."
        case .messageEncouragement: return "Un coup de pouce quand vous êtes proche de l'objectif ou après un écart."
        }
    }
}
