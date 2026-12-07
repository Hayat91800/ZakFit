import Vapor
import Fluent

struct NotificationResponseDTO: Content {
    var id: UUID
    var type: TypeNotification
    var message: String
    var dateEnvoi: Date
    var estLue: Bool
}

extension Notification {
    func toDTO() throws -> NotificationResponseDTO {
        return NotificationResponseDTO(
            id: try requireID(),
            type: type,
            message: message,
            dateEnvoi: dateEnvoi,
            estLue: estLue
        )
    }
}
