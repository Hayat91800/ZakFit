import Vapor
import Fluent

struct CreateActiviteDTO: Content, Validatable {
    var type: String
    var nom: String
    var dureeMinutes: Int
    var caloriesBrulees: Int?   
    var date: Date

    static func validations(_ validations: inout Validations) {
        validations.add("type", as: String.self, is: !.empty)
        validations.add("nom", as: String.self, is: !.empty)
        validations.add("dureeMinutes", as: Int.self, is: .range(1...))
        validations.add("caloriesBrulees", as: Int.self, is: .range(0...), required: false)
    }

    func toModel(utilisateurID: UUID, typeID: UUID) -> Activite {
        let activite = Activite()
        activite.$utilisateur.id = utilisateurID
        activite.$type.id = typeID
        activite.nom = nom
        activite.dureeMinutes = dureeMinutes
        activite.caloriesBrulees = caloriesBrulees ?? 0
        activite.date = date
        return activite
    }
}
