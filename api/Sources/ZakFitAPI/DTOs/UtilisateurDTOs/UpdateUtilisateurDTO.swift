import Vapor
import Fluent

struct UpdateUtilisateurDTO: Content, Validatable {
    let prenom: String?
    let nom: String?
    let email: String?
    let taille: Double?
    let poids: Double?
    let sexe: Sexe?
    let dateNaissance: Date?
    let niveauActivite: NiveauActivite?
    let objectifSante: ObjectifSante?
    let preferenceIDs: [UUID]?

    static func validations(_ validations: inout Validations) {
        validations.add("prenom", as: String.self, is: !.empty, required: false)
        validations.add("nom", as: String.self, is: !.empty, required: false)
        validations.add("email", as: String.self, is: .email, required: false)
        validations.add("taille", as: Double.self, is: .range(100...250), required: false)
        validations.add("poids", as: Double.self, is: .range(30...300), required: false)
    }
}
