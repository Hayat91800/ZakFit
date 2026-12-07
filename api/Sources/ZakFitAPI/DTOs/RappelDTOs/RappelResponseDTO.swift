import Vapor
import Fluent

struct RappelResponseDTO: Content {
    var id: UUID
    var type: TypeRappel
    var heureRappel: String?
    var estActif: Bool
}

extension RappelParametre {
    func toDTO() throws -> RappelResponseDTO {
        return RappelResponseDTO(
            id: try requireID(),
            type: type,
            heureRappel: heureRappel,
            estActif: estActif
        )
    }
}
