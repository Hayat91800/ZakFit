import Fluent
import Vapor

struct CatalogueController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let catalogue = routes.grouped(JWTMiddleware())
        catalogue.get("preferences", use: preferences)
        catalogue.get("types-activite", use: typesActivite)
    }

    func preferences(req: Request) async throws -> [PreferenceResponseDTO] {
        let preferences = try await PreferenceAlimentaire.query(on: req.db)
            .sort(\.$libelle, .ascending)
            .all()
        return try preferences.map { try $0.toDTO() }
    }

    func typesActivite(req: Request) async throws -> [TypeActiviteResponseDTO] {
        let types = try await TypeActivite.query(on: req.db)
            .sort(\.$nom, .ascending)
            .all()
        return try types.map { try $0.toDTO() }
    }
}
