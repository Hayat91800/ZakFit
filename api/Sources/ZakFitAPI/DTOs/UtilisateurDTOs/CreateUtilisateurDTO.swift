import Vapor
import Fluent

struct CreateUtilisateurDTO: Content, Validatable {
    var prenom: String
    var nom: String
    var email: String
    var motDePasse: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.prenom = try container.decode(String.self, forKey: .prenom)
        self.nom = try container.decode(String.self, forKey: .nom)

        let rawEmail = try container.decode(String.self, forKey: .email)
        self.email = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        self.motDePasse = try container.decode(String.self, forKey: .motDePasse)
    }

    static func validations(_ validations: inout Validations) {
        validations.add("prenom", as: String.self, is: !.empty)
        validations.add("nom", as: String.self, is: !.empty)
        validations.add("email", as: String.self, is: .email)
        validations.add("motDePasse", as: String.self, is: .count(8...))
    }

    func verifierMotDePasse() throws {
        try MotDePasseRegles.verifier(motDePasse)
    }

    func toModel(motDePasseHash: String) -> Utilisateur {
        let utilisateur = Utilisateur()
        utilisateur.prenom = prenom
        utilisateur.nom = nom
        utilisateur.email = email
        utilisateur.motDePasseHash = motDePasseHash
        utilisateur.dateInscription = Date()
        return utilisateur
    }
}
