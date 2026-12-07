import Fluent
import Vapor

struct ObjectifsController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let objectifs = routes.grouped("objectifs").grouped(JWTMiddleware())
        objectifs.get(use: index)
        objectifs.get("courant", use: courant)
        objectifs.post(use: create)
    }

    func index(req: Request) async throws -> [ObjectifResponseDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)

        let objectifs = try await Objectif.query(on: req.db)
            .filter(\.$utilisateur.$id == payload.id)
            .sort(\.$dateCreation, .ascending)
            .all()
        return try objectifs.map { try $0.toDTO() }
    }

    func courant(req: Request) async throws -> ObjectifResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)

        guard let objectif = try await Objectif.query(on: req.db)
            .filter(\.$utilisateur.$id == payload.id)
            .sort(\.$dateCreation, .descending)
            .first() else {
            throw ObjectifError.noObjectif
        }
        return try objectif.toDTO()
    }

    func create(req: Request) async throws -> ObjectifResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        try CreateObjectifDTO.validate(content: req)
        let dto = try req.content.decode(CreateObjectifDTO.self)

        let objectif = dto.toModel(utilisateurID: payload.id)

        // Transaction : l'objectif et sa notification sont enregistrés ensemble, ou rien
        try await req.db.transaction { db in
            try await objectif.save(on: db)

            let notification = Notification(
                utilisateurID: payload.id,
                type: .messageMotivant,
                message: "Nouvel objectif enregistré : \(dto.caloriesJournalieres) kcal par jour. C'est parti !"
            )
            try await notification.save(on: db)
        }
        return try objectif.toDTO()
    }
}
