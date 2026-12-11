//
//  Repas.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI


struct Repas: Codable, Identifiable, Hashable {

    let id: UUID
    var type: TypeRepas
    var date: Date
    var lignes: [LigneRepas]

    // MARK: Totaux du repas
    // Calculés à partir des lignes : on additionne chaque ligne.

    var calories: Double  { lignes.reduce(0) { $0 + $1.calories } }
    var proteines: Double { lignes.reduce(0) { $0 + $1.proteines } }
    var glucides: Double  { lignes.reduce(0) { $0 + $1.glucides } }
    var lipides: Double   { lignes.reduce(0) { $0 + $1.lipides } }
}

extension Repas {
    static let dejeuner = Repas(
        id: UUID(), type: .dejeuner, date: Date(),
        lignes: [.pouletRoti150g]
    )
}

#Preview("Total d'un repas") {
    VStack(alignment: .leading, spacing: 8) {
        Text(Repas.dejeuner.type.libelle).font(.headline)
        Text("\(Repas.dejeuner.calories, specifier: "%.0f") kcal")
        Text("P \(Repas.dejeuner.proteines, specifier: "%.1f") g · G \(Repas.dejeuner.glucides, specifier: "%.1f") g · L \(Repas.dejeuner.lipides, specifier: "%.1f") g")
    }
    .padding()
}
