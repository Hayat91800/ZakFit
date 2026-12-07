import Fluent

struct CreateLigneRepas: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(LigneRepas.schema)
            .field("id_repas", .uuid, .required, .references(Repas.schema, "id_repas", onDelete: .cascade))
            .field("id_aliment", .uuid, .required, .references(Aliment.schema, "id_aliment"))
            .field("quantite_grammes", .double, .required)
            .compositeIdentifier(over: "id_repas", "id_aliment")
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(LigneRepas.schema).delete() }
}
