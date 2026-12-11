//
//  Utilisateur.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation


struct Utilisateur: Codable, Identifiable, Hashable {

    let id: UUID
    var nom: String
    var prenom: String
    var email: String
    var taille: Double?
    var poids: Double?
    var sexe: Sexe?
    var dateNaissance: Date?
    var niveauActivite: NiveauActivite?
    var objectifSante: ObjectifSante?

    var dateInscription: Date
    var preferences: [PreferenceAlimentaire]


    var nomComplet: String { "\(prenom) \(nom)" }

    var age: Int? {
        guard let dateNaissance else { return nil }
        return Calendar.current.dateComponents([.year], from: dateNaissance, to: Date()).year
    }
}


extension Utilisateur {
    static let camille = Utilisateur(
        id: UUID(), nom: "Durand", prenom: "Camille",
        email: "camille.durand@email.fr",
        taille: 168, poids: 64,
        sexe: .femme,
        dateNaissance: Calendar.current.date(from: DateComponents(year: 1990, month: 3, day: 12)),
        niveauActivite: .modere, objectifSante: .perteDePoids,
        dateInscription: Date(),
        preferences: [.vegetarien]
    )
}
