import Fluent

struct CreateObjectif: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(Objectif.schema)
            .field("id_objectif", .uuid, .identifier(auto: false))
            .field("id_utilisateur", .uuid, .required, .references(Utilisateur.schema, "id_utilisateur", onDelete: .cascade))
            .field("date_creation", .datetime, .required)
            .field("mode_calcul_calories", .string, .required)
            .field("calories_journalieres", .int, .required)
            .field("seances_par_semaine", .int)
            .field("duree_seance_minutes", .int)
            .field("calories_brulees_jour", .int)
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(Objectif.schema).delete() }
}
