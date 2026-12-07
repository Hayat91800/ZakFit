import Vapor
import Fluent

struct PreferenceResponseDTO: Content {
    var id: UUID
    var libelle: String
}

extension PreferenceAlimentaire {
    func toDTO() throws -> PreferenceResponseDTO {
        return PreferenceResponseDTO(
            id: try requireID(),
            libelle: libelle
        )
    }
}
