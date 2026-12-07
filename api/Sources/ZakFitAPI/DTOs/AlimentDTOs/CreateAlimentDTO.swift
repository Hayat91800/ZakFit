import Vapor
import Fluent

struct CreateAlimentDTO: Content, Validatable {
    var nom: String
    var calories100g: Double
    var proteines100g: Double
    var glucides100g: Double
    var lipides100g: Double

    static func validations(_ validations: inout Validations) {
        validations.add("nom", as: String.self, is: !.empty)
        validations.add("calories100g", as: Double.self, is: .range(0...))
        validations.add("proteines100g", as: Double.self, is: .range(0...))
        validations.add("glucides100g", as: Double.self, is: .range(0...))
        validations.add("lipides100g", as: Double.self, is: .range(0...))
    }

    func toModel(createurID: UUID) -> Aliment {
        let aliment = Aliment()
        aliment.nom = nom
        aliment.calories100g = calories100g
        aliment.proteines100g = proteines100g
        aliment.glucides100g = glucides100g
        aliment.lipides100g = lipides100g
        aliment.estPersonnalise = true
        aliment.$createur.id = createurID
        return aliment
    }
}
