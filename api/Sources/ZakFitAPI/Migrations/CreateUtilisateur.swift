import Fluent

struct CreateUtilisateur: AsyncMigration {
    func prepare(on db: any Database) async throws {
        try await db.schema(Utilisateur.schema)
            .field("id_utilisateur", .uuid, .identifier(auto: false))
            .field("nom_utilisateur", .string, .required)
            .field("prenom_utilisateur", .string, .required)
            .field("email_utilisateur", .string, .required)
            .field("mot_de_passe_hash", .string, .required)
            .field("taille_utilisateur", .double)
            .field("poids_utilisateur", .double)
            .field("sexe_utilisateur", .string)
            .field("date_naissance_utilisateur", .date)
            .field("niveau_activite", .string)
            .field("objectif_sante", .string)
            .field("date_inscription", .datetime, .required)
            .unique(on: "email_utilisateur")
            .create()
    }
    func revert(on db: any Database) async throws { try await db.schema(Utilisateur.schema).delete() }
}
