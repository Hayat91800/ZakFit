//
//  Validator.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import Foundation

enum Validator {

    static func isEmailValide(_ email: String) -> Bool {
        let motif = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        // Regex: « Un ou plusieurs caractères autorisés, puis un @, puis un ou plusieurs caractères pour le domaine, puis un point, puis au moins deux lettres. »
        let texte = email.trimmingCharacters(in: .whitespaces)
        return texte.range(of: "^\(motif)$", options: .regularExpression) != nil
    }

    static func isPasswordValide(_ password: String) -> Bool {
        isLongueurSuffisante(password)
        && hasMajuscule(password)
        && hasChiffre(password)
        && hasCaractereSpecial(password)
    }

    static func isLongueurSuffisante(_ password: String) -> Bool {
        password.count >= 8
    }

    static func hasMajuscule(_ password: String) -> Bool {
        password.contains { $0.isUppercase }
    }

    static func hasChiffre(_ password: String) -> Bool {
        password.contains { $0.isNumber }
    }

    static func hasCaractereSpecial(_ password: String) -> Bool {
        password.contains { $0.isPunctuation || $0.isSymbol }
    }

    static func isQuantityValide(_ quantite: Double) -> Bool {
        quantite > 0
    }
}
