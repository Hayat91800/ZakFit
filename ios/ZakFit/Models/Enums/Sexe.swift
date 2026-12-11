//
//  Sexe.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum Sexe: String, Codable, CaseIterable, Identifiable {

    case femme      = "FEMME"
    case homme      = "HOMME"
    case nonPrecise = "NON_PRECISE"

    var id: String { rawValue }

    var libelle: String {
        switch self {
        case .femme:
            return "Femme"
        case .homme:
            return "Homme"
        case .nonPrecise:
            return "Je préfère ne pas préciser"
        }
    }
}
