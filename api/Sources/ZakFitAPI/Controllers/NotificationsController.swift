import Fluent
import Vapor

struct NotificationsController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let notifications = routes.grouped("notifications").grouped(JWTMiddleware())
        notifications.get(use: index)
        // Marquer une notification comme lue
        notifications.patch(":notificationID", use: update)
    }

    func index(req: Request) async throws -> [NotificationResponseDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)

        let notifications = try await Notification.query(on: req.db)
            .filter(\.$utilisateur.$id == payload.id)
            .sort(\.$dateEnvoi, .descending)
            .all()
        return try notifications.map { try $0.toDTO() }
    }

    func update(req: Request) async throws -> NotificationResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let data = try req.content.decode(UpdateNotificationDTO.self)

        guard let id = req.parameters.get("notificationID", as: UUID.self) else {
            throw NotificationError.invalidID
        }
        guard let notification = try await Notification.query(on: req.db)
            .filter(\.$id == id)
            .filter(\.$utilisateur.$id == payload.id)
            .first() else {
            throw NotificationError.noNotification
        }

        notification.estLue = data.estLue
        try await notification.update(on: req.db)
        return try notification.toDTO()
    }
}
