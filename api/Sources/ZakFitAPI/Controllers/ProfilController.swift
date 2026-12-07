import Fluent
import Vapor

struct ProfilController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {

        // Routes protégées par JWTMiddleware
        let profil = routes.grouped("profil").grouped(JWTMiddleware())
        profil.get(use: show)
        profil.put(use: update)
        profil.patch("mot-de-passe", use: updatePassword)
        profil.delete(use: delete)
    }

    // Retrouve l'utilisateur connecté à partir de l'id contenu dans le token
    private func utilisateurConnecte(req: Request) async throws -> Utilisateur {
        let payload = try req.auth.require(UtilisateurPayload.self)
        guard let utilisateur = try await Utilisateur.find(payload.id, on: req.db) else {
            throw UtilisateurError.noUtilisateur
        }
        return utilisateur
    }

    func show(req: Request) async throws -> UtilisateurResponseDTO {
        let utilisateur = try await utilisateurConnecte(req: req)
        try await utilisateur.$preferences.load(on: req.db)
        return try utilisateur.toDTO()
    }

    func update(req: Request) async throws -> UtilisateurResponseDTO {
        try UpdateUtilisateurDTO.validate(content: req)
        let data = try req.content.decode(UpdateUtilisateurDTO.self)
        let utilisateur = try await utilisateurConnecte(req: req)

        // Seuls les champs envoyés sont modifiés
        if let prenom = data.prenom { utilisateur.prenom = prenom }
        if let nom = data.nom { utilisateur.nom = nom }
        if let taille = data.taille { utilisateur.taille = taille }
        if let poids = data.poids { utilisateur.poids = poids }
        if let sexe = data.sexe { utilisateur.sexe = sexe }
        if let dateNaissance = data.dateNaissance { utilisateur.dateNaissance = dateNaissance }
        if let niveauActivite = data.niveauActivite { utilisateur.niveauActivite = niveauActivite }
        if let objectifSante = data.objectifSante { utilisateur.objectifSante = objectifSante }

        // Changement d'email : nettoyé, puis vérifié qu'un autre compte ne l'utilise pas déjà
        if let emailBrut = data.email {
            let email = emailBrut.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let autre = try await Utilisateur.query(on: req.db)
                .filter(\.$email == email)
                .first()
            if let autre, autre.id != utilisateur.id {
                throw UtilisateurError.takenEmail
            }
            utilisateur.email = email
        }

        // Transaction : profil et préférences sont enregistrés ensemble, ou rien
        try await req.db.transaction { db in
            try await utilisateur.update(on: db)

            // Si la liste est envoyée, elle remplace les préférences actuelles
            if let preferenceIDs = data.preferenceIDs {
                let preferences = try await PreferenceAlimentaire.query(on: db)
                    .filter(\.$id ~~ preferenceIDs)
                    .all()
                guard preferences.count == Set(preferenceIDs).count else {
                    throw UtilisateurError.noPreference
                }
                try await utilisateur.$preferences.detachAll(on: db)
                try await utilisateur.$preferences.attach(preferences, on: db)
            }
        }

        try await utilisateur.$preferences.load(on: req.db)
        return try utilisateur.toDTO()
    }

    // Fonction qui permet à l'utilisateur de modifier son mot de passe
    func updatePassword(req: Request) async throws -> HTTPStatus {
        try UpdatePasswordDTO.validate(content: req)
        let data = try req.content.decode(UpdatePasswordDTO.self)
        try data.verifierMotDePasse()

        let utilisateur = try await utilisateurConnecte(req: req)

        guard try Bcrypt.verify(data.motDePasseActuel, created: utilisateur.motDePasseHash) else {
            throw UtilisateurError.wrongPassword
        }
        guard data.nouveauMotDePasse != data.motDePasseActuel else {
            throw UtilisateurError.samePassword
        }

        utilisateur.motDePasseHash = try Bcrypt.hash(data.nouveauMotDePasse)
        try await utilisateur.update(on: req.db)
        return .noContent
    }

    // Supprime le compte (repas, activités, objectifs… sont supprimer avec ondelete cascade)
    func delete(req: Request) async throws -> HTTPStatus {
        let utilisateur = try await utilisateurConnecte(req: req)
        try await utilisateur.delete(on: req.db)
        return .noContent
    }
}
