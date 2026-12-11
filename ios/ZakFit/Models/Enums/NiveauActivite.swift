//
//  NiveauActivite.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum NiveauActivite: String, Codable, CaseIterable, Identifiable {
    
    case sedentaire      = "SEDENTAIRE"
    case legerementActif = "LEGEREMENT_ACTIF"
    case modere          = "MODERE"
    case tresActif       = "TRES_ACTIF"
    
    var id: String { rawValue }
    
    var libelle: String {
        switch self {
        case .sedentaire:
            return "Sédentaire"
        case .legerementActif:
            return "Légèrement actif"
        case .modere:
            return "Modéré"
        case .tresActif:
            return "Très actif"
        }
    }
    
    var description: String {
        switch self {
        case .sedentaire:
            return "Peu ou pas d'exercice"
        case .legerementActif:
            return "1 à 3 séances par semaine"
        case .modere:
            return "3 à 5 séances par semaine"
        case .tresActif:
            return "6 séances ou plus par semaine"
        }
    }
}
