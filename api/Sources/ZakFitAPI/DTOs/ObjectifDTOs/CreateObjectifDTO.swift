import Vapor
import Fluent

struct CreateObjectifDTO: Content, Validatable {
    var modeCalcul: ModeCalcul
    var caloriesJournalieres: Int
    var seancesParSemaine: Int?
    var dureeSeanceMinutes: Int?
    var caloriesBruleesJour: Int?

    static func validations(_ validations: inout Validations) {
        validations.add("caloriesJournalieres", as: Int.self, is: .range(1...))
        validations.add("seancesParSemaine", as: Int.self, is: .range(1...14), required: false)
        validations.add("dureeSeanceMinutes", as: Int.self, is: .range(1...), required: false)
        validations.add("caloriesBruleesJour", as: Int.self, is: .range(0...), required: false)
    }

    func toModel(utilisateurID: UUID) -> Objectif {
        let objectif = Objectif()
        objectif.$utilisateur.id = utilisateurID
        objectif.modeCalcul = modeCalcul
        objectif.caloriesJournalieres = caloriesJournalieres
        objectif.seancesParSemaine = seancesParSemaine
        objectif.dureeSeanceMinutes = dureeSeanceMinutes
        objectif.caloriesBruleesJour = caloriesBruleesJour
        return objectif
    }
}
