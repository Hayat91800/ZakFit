import Vapor
import Fluent

struct UpdateActiviteDTO: Content, Validatable {
    let type: String?
    let nom: String?
    let dureeMinutes: Int?
    let caloriesBrulees: Int?
    let date: Date?

    static func validations(_ validations: inout Validations) {
        validations.add("type", as: String.self, is: !.empty, required: false)
        validations.add("nom", as: String.self, is: !.empty, required: false)
        validations.add("dureeMinutes", as: Int.self, is: .range(1...), required: false)
        validations.add("caloriesBrulees", as: Int.self, is: .range(0...), required: false)
    }
}
