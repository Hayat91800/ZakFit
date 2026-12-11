//
//  TypeRepas.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum TypeRepas: String, Codable, CaseIterable, Identifiable {

    case petitDejeuner = "PETIT_DEJEUNER"
    case dejeuner = "DEJEUNER"
    case collation = "COLLATION"
    case diner = "DINER"

    var id: String { rawValue }

    var libelle: String {
        switch self {
        case .petitDejeuner:
            return "Petit-déjeuner"
        case .dejeuner:
            return "Déjeuner"
        case .collation:
            return "Collation"
        case .diner:
            return "Dîner"
        }
    }

    var icone: String {
        switch self {
        case .petitDejeuner:
            return "cup.and.saucer.fill"
        case .dejeuner:
            return "fork.knife"
        case .collation:
            return "leaf.fill"
        case .diner:
            return "moon.stars.fill"
        }
    }
}
