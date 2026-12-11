import Vapor

// Une ligne du résultat SQL : les totaux d'un type d'activité.
struct BilanActiviteTypeDTO: Content {
    var type: String
    var seances: Int
    var minutes: Int
    var calories: Int
}

// Bilan des activités sur une période : totaux + détail par type d'activité.
struct BilanActivitesDTO: Content {
    var debut: Date
    var fin: Date
    var seances: Int
    var minutes: Int
    var calories: Int
    var parType: [BilanActiviteTypeDTO]
}
