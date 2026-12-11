import Vapor

struct BilanActiviteTypeDTO: Content {
    var type: String
    var seances: Int
    var minutes: Int
    var calories: Int
}

struct BilanActivitesDTO: Content {
    var debut: Date
    var fin: Date
    var seances: Int
    var minutes: Int
    var calories: Int
    var parType: [BilanActiviteTypeDTO]
}
