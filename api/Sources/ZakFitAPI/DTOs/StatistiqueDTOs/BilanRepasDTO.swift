import Vapor

struct BilanRepasTypeDTO: Content {
    var type: TypeRepas
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
}

struct BilanRepasDTO: Content {
    var date: Date
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
    var parType: [BilanRepasTypeDTO]
}
