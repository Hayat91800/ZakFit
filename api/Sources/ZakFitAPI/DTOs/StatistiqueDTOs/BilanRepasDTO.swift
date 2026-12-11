import Vapor

// Une ligne du résultat SQL : les totaux d'un type de repas.
struct BilanRepasTypeDTO: Content {
    var type: TypeRepas
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
}

// Bilan nutritionnel d'une journée : totaux du jour + détail par type de repas.
struct BilanRepasDTO: Content {
    var date: Date
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
    var parType: [BilanRepasTypeDTO]
}
