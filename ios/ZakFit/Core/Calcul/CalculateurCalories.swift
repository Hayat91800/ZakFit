import Foundation

// Estime l'objectif calorique quotidien (formule de Mifflin-St Jeor).
// Résultat : métabolisme de base × facteur d'activité, ajusté selon l'objectif de santé.
enum CalculateurCalories {

    static func caloriesJournalieres(
        sexe: Sexe?, age: Int?, tailleCm: Double?, poidsKg: Double?,
        niveau: NiveauActivite?, objectif: ObjectifSante?
    ) -> Int? {
        // Sans âge, taille ou poids, on ne peut pas estimer : l'appelant utilisera une valeur par défaut.
        guard let age, let tailleCm, let poidsKg else { return nil }

        let base = 10 * poidsKg + 6.25 * tailleCm - 5 * Double(age)
        let metabolisme: Double
        switch sexe {
        case .homme: metabolisme = base + 5
        case .femme: metabolisme = base - 161
        default:     metabolisme = base - 78
        }

        let facteur: Double
        switch niveau {
        case .sedentaire:      facteur = 1.2
        case .legerementActif: facteur = 1.375
        case .modere:          facteur = 1.55
        case .tresActif:       facteur = 1.725
        case nil:              facteur = 1.375
        }

        let ajustement: Double
        switch objectif {
        case .perteDePoids: ajustement = -500
        case .priseDeMasse: ajustement = 300
        default:            ajustement = 0
        }

        let total = metabolisme * facteur + ajustement
        let arrondi = Int((total / 10).rounded()) * 10
        return max(1200, arrondi)                          
    }
}
