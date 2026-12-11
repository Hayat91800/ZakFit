//
//  LigneRepas.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct LigneRepas: Codable, Identifiable, Hashable {

    let id: UUID
    var aliment: Aliment
    var quantiteGrammes: Double

    var calories: Double  { aliment.calories100g  * quantiteGrammes / 100 }
    var proteines: Double { aliment.proteines100g * quantiteGrammes / 100 }
    var glucides: Double  { aliment.glucides100g  * quantiteGrammes / 100 }
    var lipides: Double   { aliment.lipides100g   * quantiteGrammes / 100 }
}

extension LigneRepas {
    static let pouletRoti150g = LigneRepas(id: UUID(), aliment: .pouletRoti, quantiteGrammes: 150)
}
