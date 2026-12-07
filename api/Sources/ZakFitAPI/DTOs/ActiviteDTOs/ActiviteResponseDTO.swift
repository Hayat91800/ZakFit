import Vapor
import Fluent

struct ActiviteResponseDTO: Content {
    var id: UUID
    var type: String
    var nom: String
    var dureeMinutes: Int
    var caloriesBrulees: Int
    var date: Date
}

extension Activite {
    func toDTO() throws -> ActiviteResponseDTO {
        guard let type = $type.value else {
            throw Abort(.internalServerError, reason: "Le type de l'activité n'est pas chargé.")
        }
        return ActiviteResponseDTO(
            id: try requireID(),
            type: type.nom,
            nom: nom,
            dureeMinutes: dureeMinutes,
            caloriesBrulees: caloriesBrulees,
            date: date
        )
    }
}
