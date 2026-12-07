import Vapor
import Fluent

struct TypeActiviteResponseDTO: Content {
    var id: UUID
    var nom: String
}

extension TypeActivite {
    func toDTO() throws -> TypeActiviteResponseDTO {
        return TypeActiviteResponseDTO(
            id: try requireID(),
            nom: nom
        )
    }
}
