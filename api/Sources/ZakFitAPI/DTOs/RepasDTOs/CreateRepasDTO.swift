import Vapor
import Fluent

struct CreateRepasDTO: Content, Validatable {
    var type: TypeRepas
    var date: Date
    var lignes: [CreateLigneRepasDTO]

    static func validations(_ validations: inout Validations) {
        validations.add("lignes", as: [CreateLigneRepasDTO].self, is: !.empty && .valid)
    }

    func toModel(utilisateurID: UUID) -> Repas {
        let repas = Repas()
        repas.$utilisateur.id = utilisateurID
        repas.type = type
        repas.date = date
        return repas
    }
}
