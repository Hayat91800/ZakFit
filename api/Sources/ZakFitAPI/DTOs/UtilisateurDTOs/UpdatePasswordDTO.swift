import Vapor

struct UpdatePasswordDTO: Content, Validatable {
    let motDePasseActuel: String
    let nouveauMotDePasse: String

    static func validations(_ validations: inout Validations) {
        validations.add("nouveauMotDePasse", as: String.self, is: .count(8...))
    }

    func verifierMotDePasse() throws {
        try MotDePasseRegles.verifier(nouveauMotDePasse)
    }
}
