import Vapor

struct StatistiqueQueryDTO: Content {
    var date: Date?
    var debut: Date?
    var fin: Date?
}
