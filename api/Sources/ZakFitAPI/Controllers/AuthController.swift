import Fluent
import Vapor
import JWT

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {

        // Routes publiques (pas de token) : /auth/inscription et /auth/connexion
        let authRoutes = routes.grouped("auth")
        authRoutes.post("inscription", use: inscription)
        authRoutes.post("connexion", use: connexion)
    }

    // Inscription : crée le compte puis renvoie le token et l'utilisateur
    func inscription(req: Request) async throws -> AuthResponseDTO {
        // Valide la requête selon les règles définies dans Validatable (lance un 400 si invalide)
        try CreateUtilisateurDTO.validate(content: req)

        let dto = try req.content.decode(CreateUtilisateurDTO.self)

        try dto.verifierMotDePasse()

        // Vérifie si l'email existe déjà -> erreur 409 Conflit
        let utilisateurExistant = try await Utilisateur.query(on: req.db)
            .filter(\.$email == dto.email)
            .first()
        if utilisateurExistant != nil {
            throw UtilisateurError.takenEmail
        }

        let motDePasseHash = try Bcrypt.hash(dto.motDePasse)
        let utilisateur = dto.toModel(motDePasseHash: motDePasseHash)

        // Transaction : le compte et ses 4 réglages de rappel sont enregistrés ensemble, ou rien
        try await req.db.transaction { db in
            try await utilisateur.save(on: db)

            // Un réglage par type de rappel, désactivé tant que l'utilisateur ne l'active pas
            for type in TypeRappel.allCases {
                let rappel = RappelParametre()
                rappel.$utilisateur.id = try utilisateur.requireID()
                rappel.type = type
                rappel.estActif = false
                try await rappel.save(on: db)
            }

            // Message de bienvenue : première notification de l'utilisateur
            let bienvenue = Notification(
                utilisateurID: try utilisateur.requireID(),
                type: .messageMotivant,
                message: "Bienvenue sur ZakFit \(utilisateur.prenom) ! Commence par définir ton objectif."
            )
            try await bienvenue.save(on: db)
        }

        return try await reponse(pour: utilisateur, on: req.db)
    }

    // Connexion : vérifie l'email et le mot de passe puis renvoie le token et l'utilisateur
    func connexion(req: Request) async throws -> AuthResponseDTO {
        let donnees = try req.content.decode(LoginRequest.self)
        let email = donnees.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Rechercher l'utilisateur par email
        guard let utilisateur = try await Utilisateur.query(on: req.db)
            .filter(\.$email == email)
            .first() else {
            throw UtilisateurError.failedLogin
        }

        // Vérification du mot de passe
        guard try Bcrypt.verify(donnees.motDePasse, created: utilisateur.motDePasseHash) else {
            throw UtilisateurError.failedLogin
        }

        return try await reponse(pour: utilisateur, on: req.db)
    }

    // Génère le token JWT et construit la réponse (token + utilisateur avec ses préférences)
    private func reponse(pour utilisateur: Utilisateur, on db: any Database) async throws -> AuthResponseDTO {
        try await utilisateur.$preferences.load(on: db)

        let payload = UtilisateurPayload(id: try utilisateur.requireID())
        let signer = JWTSigner.hs256(key: Secrets.jwt) // Clé secrète lue dans JWT_SECRET
        let token = try signer.sign(payload)

        return AuthResponseDTO(token: token, utilisateur: try utilisateur.toDTO())
    }
}
