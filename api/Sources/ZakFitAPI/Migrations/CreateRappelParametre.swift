import Fluent

struct CreateRappelParametre: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(RappelParametre.schema)
            .field("id_rappel", .uuid, .identifier(auto: false))
            .field("id_utilisateur", .uuid, .required, .references(Utilisateur.schema, "id_utilisateur", onDelete: .cascade))
            .field("type_rappel", .string, .required)
            .field("heure_rappel", .string)
            .field("est_actif", .bool, .required)
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(RappelParametre.schema).delete() }
}
