import Vapor
import Fluent

struct CreateLigneRepasDTO: Content, Validatable {
    var alimentID: UUID
    var quantiteGrammes: Double

    static func validations(_ validations: inout Validations) {
        validations.add("quantiteGrammes", as: Double.self, is: .range(0.1...))
    }

    func toModel(repasID: UUID) -> LigneRepas {
        return LigneRepas(
            repasID: repasID,
            alimentID: alimentID,
            quantiteGrammes: quantiteGrammes
        )
    }
}
