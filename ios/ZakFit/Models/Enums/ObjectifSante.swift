//
//  ObjectifSante.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum ObjectifSante: String, Codable, CaseIterable, Identifiable {

    case perteDePoids = "PERTE_DE_POIDS"
    case maintien     = "MAINTIEN"
    case priseDeMasse = "PRISE_DE_MASSE"

    var id: String { rawValue }

    var libelle: String {
        switch self {
        case .perteDePoids:
            return "Perte de poids"
        case .maintien:
            return "Maintien"
        case .priseDeMasse:
            return "Prise de masse"
        }
    }

    var description: String {
        switch self {
        case .perteDePoids:
            return "Déficit calorique modéré"
        case .maintien:
            return "Équilibre énergétique"
        case .priseDeMasse:
            return "Surplus calorique et protéines"
        }
    }
}
