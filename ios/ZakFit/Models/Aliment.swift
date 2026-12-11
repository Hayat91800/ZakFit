//
//  Aliment.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct Aliment: Codable, Identifiable, Hashable {

    let id: UUID
    var nom: String
    var calories100g: Double
    var proteines100g: Double
    var glucides100g: Double
    var lipides100g: Double
    var estPersonnalise: Bool
    var idCreateur: UUID?
}

extension Aliment {
    static let pouletRoti = Aliment(
        id: UUID(), nom: "Poulet rôti",
        calories100g: 165, proteines100g: 31, glucides100g: 0, lipides100g: 3.6,
        estPersonnalise: false, idCreateur: nil
    )

    static let rizBasmati = Aliment(
        id: UUID(), nom: "Riz basmati cuit",
        calories100g: 130, proteines100g: 2.7, glucides100g: 28.9, lipides100g: 0.3,
        estPersonnalise: false, idCreateur: nil
    )

    static let banane = Aliment(
        id: UUID(), nom: "Banane",
        calories100g: 89, proteines100g: 1.1, glucides100g: 22.8, lipides100g: 0.3,
        estPersonnalise: false, idCreateur: nil
    )
}
