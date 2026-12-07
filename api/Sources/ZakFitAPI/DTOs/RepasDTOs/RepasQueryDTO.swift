import Vapor

struct RepasQueryDTO: Content {
    var date: Date?
    var debut: Date?
    var fin: Date?
}
