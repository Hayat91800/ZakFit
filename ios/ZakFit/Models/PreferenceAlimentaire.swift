//
//  PreferenceAlimentaire.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct PreferenceAlimentaire: Codable, Identifiable, Hashable {

    let id: UUID
    var libelle: String   
}

extension PreferenceAlimentaire {
    static let vegetarien = PreferenceAlimentaire(id: UUID(), libelle: "Végétarien")
    static let sansGluten = PreferenceAlimentaire(id: UUID(), libelle: "Sans gluten")
}

extension PreferenceAlimentaire {
    static let vegan       = PreferenceAlimentaire(id: UUID(), libelle: "Végan")
    static let sansLactose = PreferenceAlimentaire(id: UUID(), libelle: "Sans lactose")
    static let halal       = PreferenceAlimentaire(id: UUID(), libelle: "Halal")

    /// Liste proposée à l'onboarding et dans le profil (plus tard : renvoyée par l'API).
    static let catalogue: [PreferenceAlimentaire] = [.vegetarien, .vegan, .sansGluten, .sansLactose, .halal]
}
