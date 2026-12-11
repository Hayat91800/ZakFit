//
//  Activite.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct Activite: Codable, Identifiable, Hashable {

    let id: UUID
    var type: TypeActivite
    var nom: String
    var dureeMinutes: Int
    var caloriesBrulees: Int?
    var date: Date
}

extension Activite {
    static let coursePied = Activite(
        id: UUID(), type: .cardio, nom: "Course à pied",
        dureeMinutes: 30, caloriesBrulees: 320, date: Date()
    )

    static let yoga = Activite(
        id: UUID(), type: .yoga, nom: "Yoga",
        dureeMinutes: 22, caloriesBrulees: 160, date: Date()
    )
}
