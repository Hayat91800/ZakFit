import Fluent
import Vapor

final class LigneRepas: Model, @unchecked Sendable {
    static let schema = "ligne_repas"

    final class IDs: Fields, Hashable, @unchecked Sendable {
        @Parent(key: "id_repas") var repas: Repas
        @Parent(key: "id_aliment") var aliment: Aliment

        init() {}
        init(repasID: UUID, alimentID: UUID) {
            $repas.id = repasID
            $aliment.id = alimentID
        }
        static func == (l: IDs, r: IDs) -> Bool {
            l.$repas.id == r.$repas.id && l.$aliment.id == r.$aliment.id
        }
        func hash(into h: inout Hasher) {
            h.combine($repas.id)
            h.combine($aliment.id)
        }
    }

    @CompositeID var id: IDs?
    @Field(key: "quantite_grammes") var quantiteGrammes: Double


    init() {}
    init(repasID: UUID, alimentID: UUID, quantiteGrammes: Double) {
        self.id = IDs(repasID: repasID, alimentID: alimentID)
        self.quantiteGrammes = quantiteGrammes
    }
}
