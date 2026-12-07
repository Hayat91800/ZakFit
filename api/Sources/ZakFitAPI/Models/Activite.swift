import Fluent
import Vapor

final class Activite: Model, @unchecked Sendable {
    static let schema = "activite"

    @ID(custom: "id_activite", generatedBy: .random) var id: UUID?
    @Parent(key: "id_utilisateur") var utilisateur: Utilisateur
    @Parent(key: "id_type_activite") var type: TypeActivite
    @Field(key: "nom_activite") var nom: String
    @Field(key: "duree_minutes") var dureeMinutes: Int
    @Field(key: "calories_brulees") var caloriesBrulees: Int
    @Field(key: "date_activite") var date: Date

    init() {}
}
