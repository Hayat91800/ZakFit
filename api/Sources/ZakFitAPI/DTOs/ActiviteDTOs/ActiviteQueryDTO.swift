import Vapor

struct ActiviteQueryDTO: Content {
    var type: String?
    var dureeMin: Int?
    var dureeMax: Int?
    var debut: Date?
    var fin: Date?
    var tri: String?
    var ordre: String?
}
