import Fluent

struct CreateAliment: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(Aliment.schema)
            .field("id_aliment", .uuid, .identifier(auto: false))
            .field("nom_aliment", .string, .required)
            .field("calories_100g", .double, .required)
            .field("proteines_100g", .double, .required)
            .field("glucides_100g", .double, .required)
            .field("lipides_100g", .double, .required)
            .field("est_personnalise", .bool, .required)
            .field("id_createur", .uuid, .references(Utilisateur.schema, "id_utilisateur", onDelete: .setNull))
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(Aliment.schema).delete() }
}
