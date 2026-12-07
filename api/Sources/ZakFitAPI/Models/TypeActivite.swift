import Fluent
import Vapor

final class TypeActivite: Model, @unchecked Sendable {
    static let schema = "type_activite"

    @ID(custom: "id_type_activite", generatedBy: .random) var id: UUID?
    @Field(key: "nom_type_activite") var nom: String

    init() {}
    init(nom: String) { self.nom = nom }
}
