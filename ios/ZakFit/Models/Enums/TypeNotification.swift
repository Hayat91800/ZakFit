//
//  TypeNotification.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum TypeNotification: String, Codable, CaseIterable, Identifiable {

    case rappelEntrainement   = "RAPPEL_ENTRAINEMENT"
    case rappelPoids          = "RAPPEL_POIDS"
    case messageMotivant      = "MESSAGE_MOTIVANT"
    case messageEncouragement = "MESSAGE_ENCOURAGEMENT"

    var id: String { rawValue }

    var libelle: String {
        switch self {
        case .rappelEntrainement:
            return "Rappel d'entraînement"
        case .rappelPoids:
            return "Rappel de pesée"
        case .messageMotivant:
            return "Message motivant"
        case .messageEncouragement:
            return "Encouragement"
        }
    }

    var icone: String {
        switch self {
        case .rappelEntrainement:
            return "figure.run"
        case .rappelPoids:
            return "scalemass.fill"
        case .messageMotivant:
            return "star.fill"
        case .messageEncouragement:
            return "heart.fill"
        }
    }
}
