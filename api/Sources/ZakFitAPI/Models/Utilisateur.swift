import Fluent
import Vapor

final class Utilisateur: Model, Authenticatable, @unchecked Sendable {
    static let schema = "utilisateur"

    @ID(custom: "id_utilisateur", generatedBy: .random) var id: UUID?
    @Field(key: "nom_utilisateur") var nom: String
    @Field(key: "prenom_utilisateur") var prenom: String
    @Field(key: "email_utilisateur") var email: String
    @Field(key: "mot_de_passe_hash") var motDePasseHash: String
    @OptionalField(key: "taille_utilisateur") var taille: Double?
    @OptionalField(key: "poids_utilisateur") var poids: Double?
    @OptionalField(key: "sexe_utilisateur") var sexe: Sexe?
    @OptionalField(key: "date_naissance_utilisateur") var dateNaissance: Date?
    @OptionalField(key: "niveau_activite") var niveauActivite: NiveauActivite?
    @OptionalField(key: "objectif_sante") var objectifSante: ObjectifSante?
    @Field(key: "date_inscription") var dateInscription: Date

    @Siblings(through: UtilisateurPreference.self, from: \.$id.$utilisateur, to: \.$id.$preference)
    var preferences: [PreferenceAlimentaire]

    init() {}

    init(nom: String, prenom: String, email: String, motDePasseHash: String) {
        self.nom = nom
        self.prenom = prenom
        self.email = email
        self.motDePasseHash = motDePasseHash
        self.dateInscription = Date()
    }
}
