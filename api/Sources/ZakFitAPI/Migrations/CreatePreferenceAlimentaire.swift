import Fluent

struct CreatePreferenceAlimentaire: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(PreferenceAlimentaire.schema)
            .field("id_preference", .uuid, .identifier(auto: false))
            .field("libelle_preference", .string, .required)
            .unique(on: "libelle_preference")
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(PreferenceAlimentaire.schema).delete() }
}
