import Vapor
import Fluent

struct AlimentResponseDTO: Content {
    var id: UUID
    var nom: String
    var calories100g: Double
    var proteines100g: Double
    var glucides100g: Double
    var lipides100g: Double
    var estPersonnalise: Bool
    var idCreateur: UUID?
}

extension Aliment {
    func toDTO() throws -> AlimentResponseDTO {
        return AlimentResponseDTO(
            id: try requireID(),
            nom: nom,
            calories100g: calories100g,
            proteines100g: proteines100g,
            glucides100g: glucides100g,
            lipides100g: lipides100g,
            estPersonnalise: estPersonnalise,
            idCreateur: $createur.id
        )
    }
}
