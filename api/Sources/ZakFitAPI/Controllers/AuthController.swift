import Fluent
import Vapor
import JWT

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {

        let authRoutes = routes.grouped("auth")
        authRoutes.post("inscription", use: inscription)
        authRoutes.post("connexion", use: connexion)
    }

    func inscription(req: Request) async throws -> AuthResponseDTO {
        try CreateUtilisateurDTO.validate(content: req)

        let dto = try req.content.decode(CreateUtilisateurDTO.self)

        try dto.verifierMotDePasse()

        let utilisateurExistant = try await Utilisateur.query(on: req.db)
            .filter(\.$email == dto.email)
            .first()
        if utilisateurExistant != nil {
            throw UtilisateurError.takenEmail
        }

        let motDePasseHash = try Bcrypt.hash(dto.motDePasse)
        let utilisateur = dto.toModel(motDePasseHash: motDePasseHash)

        try await req.db.transaction { db in
            try await utilisateur.save(on: db)

            for type in TypeRappel.allCases {
                let rappel = RappelParametre()
                rappel.$utilisateur.id = try utilisateur.requireID()
                rappel.type = type
                rappel.estActif = false
                try await rappel.save(on: db)
            }

            let bienvenue = Notification(
                utilisateurID: try utilisateur.requireID(),
                type: .messageMotivant,
                message: "Bienvenue sur ZakFit \(utilisateur.prenom) ! Commence par définir ton objectif."
            )
            try await bienvenue.save(on: db)
        }

        return try await reponse(pour: utilisateur, on: req.db)
    }

    func connexion(req: Request) async throws -> AuthResponseDTO {
        let donnees = try req.content.decode(LoginRequest.self)
        let email = donnees.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard let utilisateur = try await Utilisateur.query(on: req.db)
            .filter(\.$email == email)
            .first() else {
            throw UtilisateurError.failedLogin
        }

        guard try Bcrypt.verify(donnees.motDePasse, created: utilisateur.motDePasseHash) else {
            throw UtilisateurError.failedLogin
        }

        return try await reponse(pour: utilisateur, on: req.db)
    }

    private func reponse(pour utilisateur: Utilisateur, on db: any Database) async throws -> AuthResponseDTO {
        try await utilisateur.$preferences.load(on: db)

        let payload = UtilisateurPayload(id: try utilisateur.requireID())
        let signer = JWTSigner.hs256(key: Secrets.jwt)
        let token = try signer.sign(payload)

        return AuthResponseDTO(token: token, utilisateur: try utilisateur.toDTO())
    }
}
