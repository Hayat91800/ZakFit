//
//  AppNotification.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

struct AppNotification: Codable, Identifiable, Hashable {

    let id: UUID
    var type: TypeNotification
    var message: String
    var dateEnvoi: Date
    var estLue: Bool

    var titre: String { type.libelle }
}

extension AppNotification {
    static let rappelEntrainement = AppNotification(
        id: UUID(), type: .rappelEntrainement,
        message: "N'oubliez pas votre séance de cardio aujourd'hui ! Vous êtes à 80 % de votre objectif hebdomadaire d'activité.",
        dateEnvoi: Date(), estLue: false
    )
}
