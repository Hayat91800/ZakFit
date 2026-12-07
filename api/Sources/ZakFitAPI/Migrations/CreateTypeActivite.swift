import Fluent

struct CreateTypeActivite: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(TypeActivite.schema)
            .field("id_type_activite", .uuid, .identifier(auto: false))
            .field("nom_type_activite", .string, .required)
            .unique(on: "nom_type_activite")
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(TypeActivite.schema).delete() }
}
