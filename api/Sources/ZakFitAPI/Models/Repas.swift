import Fluent
import Vapor

final class Repas: Model, @unchecked Sendable {
    static let schema = "repas"

    @ID(custom: "id_repas", generatedBy: .random) var id: UUID?
    @Parent(key: "id_utilisateur") var utilisateur: Utilisateur
    @Field(key: "type_repas") var type: TypeRepas
    @Field(key: "date_repas") var date: Date
    @Field(key: "calories_totales") var caloriesTotales: Int
    @Field(key: "proteines_totales") var proteinesTotales: Double
    @Field(key: "glucides_totaux") var glucidesTotaux: Double
    @Field(key: "lipides_totaux") var lipidesTotaux: Double

    @Children(for: \.$id.$repas) var lignes: [LigneRepas]

    init() {
        self.caloriesTotales = 0
        self.proteinesTotales = 0
        self.glucidesTotaux = 0
        self.lipidesTotaux = 0
    }
}
