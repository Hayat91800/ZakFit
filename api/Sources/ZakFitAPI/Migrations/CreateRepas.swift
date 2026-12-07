import Fluent

struct CreateRepas: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(Repas.schema)
            .field("id_repas", .uuid, .identifier(auto: false))
            .field("id_utilisateur", .uuid, .required, .references(Utilisateur.schema, "id_utilisateur", onDelete: .cascade))
            .field("type_repas", .string, .required)
            .field("date_repas", .date, .required)
            .field("calories_totales", .int, .required)
            .field("proteines_totales", .double, .required)
            .field("glucides_totaux", .double, .required)
            .field("lipides_totaux", .double, .required)
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(Repas.schema).delete() }
}
