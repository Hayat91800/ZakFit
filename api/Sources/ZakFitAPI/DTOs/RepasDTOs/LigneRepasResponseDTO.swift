import Vapor
import Fluent

struct LigneRepasResponseDTO: Content {
    var aliment: AlimentResponseDTO
    var quantiteGrammes: Double
}

extension LigneRepas {
    func toDTO() throws -> LigneRepasResponseDTO {
        guard let aliment = id?.$aliment.value else {
            throw Abort(.internalServerError, reason: "L'aliment de la ligne n'est pas chargé.")
        }
        return LigneRepasResponseDTO(
            aliment: try aliment.toDTO(),
            quantiteGrammes: quantiteGrammes
        )
    }
}
