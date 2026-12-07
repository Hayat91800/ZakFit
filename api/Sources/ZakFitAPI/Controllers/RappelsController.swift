import Fluent
import Vapor

struct RappelsController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let rappels = routes.grouped("rappels").grouped(JWTMiddleware())
        rappels.get(use: index)
        rappels.put(":rappelID", use: update)
    }

    func index(req: Request) async throws -> [RappelResponseDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)

        let rappels = try await RappelParametre.query(on: req.db)
            .filter(\.$utilisateur.$id == payload.id)
            .all()
        return try rappels.map { try $0.toDTO() }
    }

    func update(req: Request) async throws -> RappelResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        try UpdateRappelDTO.validate(content: req)
        let data = try req.content.decode(UpdateRappelDTO.self)
        try data.verifierHeure()

        guard let id = req.parameters.get("rappelID", as: UUID.self) else {
            throw RappelError.invalidID
        }
        guard let rappel = try await RappelParametre.query(on: req.db)
            .filter(\.$id == id)
            .filter(\.$utilisateur.$id == payload.id)
            .first() else {
            throw RappelError.noRappel
        }

        // Seuls les champs envoyés sont modifiés
        if let estActif = data.estActif { rappel.estActif = estActif }
        if let heureRappel = data.heureRappel { rappel.heureRappel = heureRappel }

        try await rappel.update(on: req.db)
        return try rappel.toDTO()
    }
}
