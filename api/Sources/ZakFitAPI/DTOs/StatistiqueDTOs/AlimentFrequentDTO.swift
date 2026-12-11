import Vapor

// Une ligne du résultat SQL : un aliment et la quantité totale consommée.
struct AlimentFrequentDTO: Content {
    var nom: String
    var nombreRepas: Int
    var quantiteGrammes: Double
}
