import Fluent
import Vapor

struct AlimentsController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let aliments = routes.grouped("aliments").grouped(JWTMiddleware())
        aliments.get(use: index)
        aliments.post(use: create)
        aliments.delete(":alimentID", use: delete)
    }

    func index(req: Request) async throws -> [AlimentResponseDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let params = try req.query.decode(AlimentQueryDTO.self)

        let query = Aliment.query(on: req.db)
            .group(.or) { groupe in
                groupe.filter(\.$estPersonnalise == false)
                groupe.filter(\.$createur.$id == payload.id)
            }

        if let recherche = params.recherche, !recherche.isEmpty {
            query.filter(\.$nom ~~ recherche)
        }

        let aliments = try await query.sort(\.$nom, .ascending).limit(100).all()
        return try aliments.map { try $0.toDTO() }
    }

    func create(req: Request) async throws -> AlimentResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        try CreateAlimentDTO.validate(content: req)
        let dto = try req.content.decode(CreateAlimentDTO.self)

        let aliment = dto.toModel(createurID: payload.id)
        try await aliment.save(on: req.db)
        return try aliment.toDTO()
    }

    func delete(req: Request) async throws -> HTTPStatus {
        let payload = try req.auth.require(UtilisateurPayload.self)

        guard let id = req.parameters.get("alimentID", as: UUID.self) else {
            throw AlimentError.invalidID
        }

        guard let aliment = try await Aliment.find(id, on: req.db),
              aliment.estPersonnalise,
              aliment.$createur.id == payload.id else {
            throw AlimentError.noAliment
        }

        let nombreDeLignes = try await LigneRepas.query(on: req.db)
            .filter(\.$id.$aliment.$id == id)
            .count()
        guard nombreDeLignes == 0 else {
            throw AlimentError.usedInRepas
        }

        try await aliment.delete(on: req.db)
        return .noContent
    }
}
