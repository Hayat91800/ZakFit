import Fluent

struct CreateUtilisateurPreference: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(UtilisateurPreference.schema)
            .field("id_utilisateur", .uuid, .required, .references(Utilisateur.schema, "id_utilisateur", onDelete: .cascade))
            .field("id_preference", .uuid, .required, .references(PreferenceAlimentaire.schema, "id_preference", onDelete: .cascade))
            .compositeIdentifier(over: "id_utilisateur", "id_preference")
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(UtilisateurPreference.schema).delete() }
}
