import Fluent
import Vapor

final class Aliment: Model, @unchecked Sendable {
    static let schema = "aliment"

    @ID(custom: "id_aliment", generatedBy: .random) var id: UUID?
    @Field(key: "nom_aliment") var nom: String
    @Field(key: "calories_100g") var calories100g: Double
    @Field(key: "proteines_100g") var proteines100g: Double
    @Field(key: "glucides_100g") var glucides100g: Double
    @Field(key: "lipides_100g") var lipides100g: Double
    @Field(key: "est_personnalise") var estPersonnalise: Bool
    @OptionalParent(key: "id_createur") var createur: Utilisateur?

    init() {
        self.estPersonnalise = false
    }
}
