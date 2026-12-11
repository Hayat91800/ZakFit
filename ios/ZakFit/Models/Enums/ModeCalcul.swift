//
//  ModeCalcul.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum ModeCalcul: String, Codable, CaseIterable, Identifiable {
    
    case automatique  = "AUTOMATIQUE"
    case personnalise = "PERSONNALISE"
    
    var id: String { rawValue }
    
    var libelle: String {
        switch self {
        case .automatique:  return "Automatique"
        case .personnalise: return "Personnalisé"
        }
    }
}
