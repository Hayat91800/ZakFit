import Fluent
import Vapor

struct ActivitesController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let activites = routes.grouped("activites").grouped(JWTMiddleware())
        activites.get(use: index)
        activites.post(use: create)

        activites.group(":activiteID") { uneActivite in
            uneActivite.get(use: show)
            uneActivite.put(use: update)
            uneActivite.delete(use: delete)
        }
    }

    func index(req: Request) async throws -> [ActiviteResponseDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let params = try req.query.decode(ActiviteQueryDTO.self)
        let calendrier = Calendar.current

        let query = Activite.query(on: req.db)
            .filter(\.$utilisateur.$id == payload.id)
            .with(\.$type)

        // Filtre par type d'activité
        if let nomType = params.type, !nomType.isEmpty {
            let type = try await trouverType(nomType, on: req.db)
            let typeID = try type.requireID()
            query.filter(\.$type.$id == typeID)
        }

        // Filtre par durée
        if let dureeMin = params.dureeMin {
            query.filter(\.$dureeMinutes >= dureeMin)
        }
        if let dureeMax = params.dureeMax {
            query.filter(\.$dureeMinutes <= dureeMax)
        }

        // Filtre par période
        if let debut = params.debut {
            query.filter(\.$date >= calendrier.startOfDay(for: debut))
        }
        if let fin = params.fin {
            let debutDuLendemain = calendrier.date(byAdding: .day, value: 1, to: calendrier.startOfDay(for: fin)) ?? fin
            query.filter(\.$date < debutDuLendemain)
        }

        // Tri (par défaut : date, du plus récent au plus ancien)
        let sens: DatabaseQuery.Sort.Direction = (params.ordre?.lowercased() == "asc") ? .ascending : .descending
        if params.tri?.lowercased() == "duree" {
            query.sort(\.$dureeMinutes, sens)
        } else {
            query.sort(\.$date, sens)
        }

        let activites = try await query.all()
        return try activites.map { try $0.toDTO() }
    }

    func show(req: Request) async throws -> ActiviteResponseDTO {
        let activite = try await fetchActivite(req)
        return try activite.toDTO()
    }

    func create(req: Request) async throws -> ActiviteResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        try CreateActiviteDTO.validate(content: req)
        let dto = try req.content.decode(CreateActiviteDTO.self)

        // Retrouve la ligne du catalogue (CARDIO, MUSCULATION, YOGA, MARCHE)
        let type = try await trouverType(dto.type, on: req.db)

        let activite = dto.toModel(utilisateurID: payload.id, typeID: try type.requireID())

        // Transaction : l'activité et sa notification sont enregistrées ensemble, ou rien
        try await req.db.transaction { db in
            try await activite.save(on: db)

            let notification = Notification(
                utilisateurID: payload.id,
                type: .messageEncouragement,
                message: "Bravo pour ta séance « \(dto.nom) » de \(dto.dureeMinutes) minutes !"
            )
            try await notification.save(on: db)
        }

        try await activite.$type.load(on: req.db)
        return try activite.toDTO()
    }

    func update(req: Request) async throws -> ActiviteResponseDTO {
        try UpdateActiviteDTO.validate(content: req)
        let data = try req.content.decode(UpdateActiviteDTO.self)
        let activite = try await fetchActivite(req)

        // Seuls les champs envoyés sont modifiés
        if let nomType = data.type {
            let type = try await trouverType(nomType, on: req.db)
            activite.$type.id = try type.requireID()
        }
        if let nom = data.nom { activite.nom = nom }
        if let dureeMinutes = data.dureeMinutes { activite.dureeMinutes = dureeMinutes }
        if let caloriesBrulees = data.caloriesBrulees { activite.caloriesBrulees = caloriesBrulees }
        if let date = data.date { activite.date = date }

        try await activite.update(on: req.db)

        try await activite.$type.load(on: req.db)
        return try activite.toDTO()
    }

    func delete(req: Request) async throws -> HTTPStatus {
        let activite = try await fetchActivite(req)
        try await activite.delete(on: req.db)
        return .noContent
    }

    // Retrouve une activité à partir de l'URL, en vérifiant qu'elle appartient à l'utilisateur
    private func fetchActivite(_ req: Request) async throws -> Activite {
        let payload = try req.auth.require(UtilisateurPayload.self)

        guard let id = req.parameters.get("activiteID", as: UUID.self) else {
            throw ActiviteError.invalidID
        }
        guard let activite = try await Activite.query(on: req.db)
            .filter(\.$id == id)
            .filter(\.$utilisateur.$id == payload.id)
            .with(\.$type)
            .first() else {
            throw ActiviteError.noActivite
        }
        return activite
    }

    // Retrouve un type d'activité par son nom (insensible à la casse)
    private func trouverType(_ nom: String, on db: any Database) async throws -> TypeActivite {
        guard let type = try await TypeActivite.query(on: db)
            .filter(\.$nom == nom.uppercased())
            .first() else {
            throw ActiviteError.invalidType
        }
        return type
    }
}
