import Vapor
import Fluent

struct ObjectifResponseDTO: Content {
    var id: UUID
    var modeCalcul: ModeCalcul
    var caloriesJournalieres: Int
    var seancesParSemaine: Int?
    var dureeSeanceMinutes: Int?
    var caloriesBruleesJour: Int?
}

extension Objectif {
    func toDTO() throws -> ObjectifResponseDTO {
        return ObjectifResponseDTO(
            id: try requireID(),
            modeCalcul: modeCalcul,
            caloriesJournalieres: caloriesJournalieres,
            seancesParSemaine: seancesParSemaine,
            dureeSeanceMinutes: dureeSeanceMinutes,
            caloriesBruleesJour: caloriesBruleesJour
        )
    }
}
