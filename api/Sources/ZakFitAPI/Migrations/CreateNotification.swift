import Fluent

struct CreateNotification: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(Notification.schema)
            .field("id_notification", .uuid, .identifier(auto: false))
            .field("id_utilisateur", .uuid, .required, .references(Utilisateur.schema, "id_utilisateur", onDelete: .cascade))
            .field("type_notification", .string, .required)
            .field("message_notification", .string, .required)
            .field("date_envoi_notification", .datetime, .required)
            .field("est_lue", .bool, .required)
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(Notification.schema).delete() }
}
