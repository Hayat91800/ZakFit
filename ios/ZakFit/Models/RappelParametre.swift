//
//  RappelParametre.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct RappelParametre: Codable, Identifiable, Hashable {

    let id: UUID
    var type: TypeRappel
    var heureRappel: String
    var estActif: Bool
}

extension RappelParametre {
    static let rappelPoids = RappelParametre(id: UUID(), type: .poids, heureRappel: "08:00", estActif: true)
}
