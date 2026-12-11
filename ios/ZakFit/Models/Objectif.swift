//
//  Objectif.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct Objectif: Codable, Identifiable, Hashable {

    let id: UUID
    var modeCalcul: ModeCalcul          
    var caloriesJournalieres: Int
    var seancesParSemaine: Int?
    var dureeSeanceMinutes: Int?
    var caloriesBruleesJour: Int?
}

extension Objectif {
    static let exemple = Objectif(
        id: UUID(), modeCalcul: .automatique, caloriesJournalieres: 2000,
        seancesParSemaine: 4, dureeSeanceMinutes: 45, caloriesBruleesJour: 500
    )
}
