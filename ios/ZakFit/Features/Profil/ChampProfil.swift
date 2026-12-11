import Foundation

enum ChampProfil: String, Identifiable {
    case sexe, age, taille, poids, niveau, objectif, preferences

    var id: String { rawValue }

    var titre: String {
        switch self {
        case .sexe:        return "Modifier mon sexe"
        case .age:         return "Modifier ma date de naissance"
        case .taille:      return "Modifier ma taille"
        case .poids:       return "Modifier mon poids"
        case .niveau:      return "Modifier mon niveau d’activité"
        case .objectif:    return "Choisir un objectif"
        case .preferences: return "Préférences alimentaires"
        }
    }
}
