import Vapor
import Fluent

struct RepasResponseDTO: Content {
    var id: UUID
    var type: TypeRepas
    var date: Date
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
    var lignes: [LigneRepasResponseDTO]
}

extension Repas {
    func toDTO() throws -> RepasResponseDTO {
        return RepasResponseDTO(
            id: try requireID(),
            type: type,
            date: date,
            calories: caloriesTotales,
            proteines: proteinesTotales,
            glucides: glucidesTotaux,
            lipides: lipidesTotaux,
            lignes: try ($lignes.value ?? []).map { try $0.toDTO() }
        )
    }
}
