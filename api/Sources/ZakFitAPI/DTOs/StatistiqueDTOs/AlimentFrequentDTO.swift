import Vapor

struct AlimentFrequentDTO: Content {
    var nom: String
    var nombreRepas: Int
    var quantiteGrammes: Double
}
