//
//  TypeActivity.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum TypeActivite: String, Codable, CaseIterable, Identifiable {

    case cardio      = "CARDIO"
    case musculation = "MUSCULATION"
    case yoga        = "YOGA"
    case marche      = "MARCHE"

    var id: String { rawValue }

    var libelle: String {
        switch self {
        case .cardio:
            return "Cardio"
        case .musculation:
            return "Musculation"
        case .yoga:
            return "Yoga"
        case .marche:
            return "Marche"
        }
    }

    var icone: String {
        switch self {
        case .cardio:
            return "figure.run"
        case .musculation:
            return "dumbbell.fill"
        case .yoga:
            return "figure.yoga"
        case .marche:
            return "figure.walk"
        }
    }
}
