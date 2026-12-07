import Fluent

struct CreateActivite: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(Activite.schema)
            .field("id_activite", .uuid, .identifier(auto: false))
            .field("id_utilisateur", .uuid, .required, .references(Utilisateur.schema, "id_utilisateur", onDelete: .cascade))
            .field("id_type_activite", .uuid, .required, .references(TypeActivite.schema, "id_type_activite"))
            .field("nom_activite", .string, .required)
            .field("duree_minutes", .int, .required)
            .field("calories_brulees", .int, .required)
            .field("date_activite", .date, .required)
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(Activite.schema).delete() }
}
