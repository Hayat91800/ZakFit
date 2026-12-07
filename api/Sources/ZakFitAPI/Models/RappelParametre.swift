import Fluent
import Vapor

final class RappelParametre: Model, @unchecked Sendable {
    static let schema = "rappel_parametre"

    @ID(custom: "id_rappel", generatedBy: .random) var id: UUID?
    @Parent(key: "id_utilisateur") var utilisateur: Utilisateur
    @Field(key: "type_rappel") var type: TypeRappel
    @OptionalField(key: "heure_rappel") var heureRappel: String?
    @Field(key: "est_actif") var estActif: Bool

    init() {}
}
