import Fluent
import Vapor

struct RepasController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let repas = routes.grouped("repas").grouped(JWTMiddleware())
        repas.get(use: index)
        repas.post(use: create)

        repas.group(":repasID") { unRepas in
            unRepas.get(use: show)
            unRepas.delete(use: delete)
            unRepas.delete("lignes", ":alimentID", use: deleteLigne)
        }
    }

    func index(req: Request) async throws -> [RepasResponseDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let params = try req.query.decode(RepasQueryDTO.self)
        let calendrier = Calendar.current

        let query = Repas.query(on: req.db)
            .filter(\.$utilisateur.$id == payload.id)

        if let jour = params.date {
            let debut = calendrier.startOfDay(for: jour)
            let finDuJour = calendrier.date(byAdding: .day, value: 1, to: debut) ?? debut
            query.filter(\.$date >= debut)
            query.filter(\.$date < finDuJour)
        }
        if let debut = params.debut {
            query.filter(\.$date >= calendrier.startOfDay(for: debut))
        }
        if let fin = params.fin {
            let debutDuLendemain = calendrier.date(byAdding: .day, value: 1, to: calendrier.startOfDay(for: fin)) ?? fin
            query.filter(\.$date < debutDuLendemain)
        }

        let repas = try await query
            .sort(\.$date, .descending)
            .with(\.$lignes, { ligne in ligne.with(\.$id.$aliment) })
            .all()
        return try repas.map { try $0.toDTO() }
    }

    func show(req: Request) async throws -> RepasResponseDTO {
        let repas = try await fetchRepas(req)
        return try repas.toDTO()
    }

    func create(req: Request) async throws -> RepasResponseDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        try CreateRepasDTO.validate(content: req)
        let dto = try req.content.decode(CreateRepasDTO.self)

        // La validation du repas ne contrôle pas les quantités des lignes : on le fait ici.
        guard dto.lignes.allSatisfy({ $0.quantiteGrammes >= 0.1 }) else {
            throw RepasError.invalidQuantity
        }
        
        let alimentIDs = dto.lignes.map { $0.alimentID }
        guard Set(alimentIDs).count == alimentIDs.count else {
            throw RepasError.duplicateAliment
        }
        
        let aliments = try await Aliment.query(on: req.db)
            .filter(\.$id ~~ alimentIDs)
            .group(.or) { groupe in
                groupe.filter(\.$estPersonnalise == false)
                groupe.filter(\.$createur.$id == payload.id)
            }
            .all()
        guard aliments.count == alimentIDs.count else {
            throw RepasError.noAliment
        }
        
        let repas = dto.toModel(utilisateurID: payload.id)
        var calories = 0.0
        var proteines = 0.0
        var glucides = 0.0
        var lipides = 0.0
        for ligne in dto.lignes {
            guard let aliment = aliments.first(where: { $0.id == ligne.alimentID }) else {
                throw RepasError.noAliment
            }
            let facteur = ligne.quantiteGrammes / 100
            calories += aliment.calories100g * facteur
            proteines += aliment.proteines100g * facteur
            glucides += aliment.glucides100g * facteur
            lipides += aliment.lipides100g * facteur
        }
        repas.caloriesTotales = Int(calories.rounded())
        repas.proteinesTotales = proteines
        repas.glucidesTotaux = glucides
        repas.lipidesTotaux = lipides

        let repasID = try await req.db.transaction { db -> UUID in
            try await repas.save(on: db)
            let repasID = try repas.requireID()
            for ligne in dto.lignes {
                try await ligne.toModel(repasID: repasID).create(on: db)
            }
            return repasID
        }

        return try await charger(repasID, on: req.db).toDTO()
    }

    func delete(req: Request) async throws -> HTTPStatus {
        let repas = try await fetchRepas(req)

        try await repas.delete(on: req.db)
        return .noContent
    }

    func deleteLigne(req: Request) async throws -> Response {
        let repas = try await fetchRepas(req)

        guard let alimentID = req.parameters.get("alimentID", as: UUID.self) else {
            throw RepasError.invalidID
        }
        let lignes = repas.$lignes.value ?? []
        guard let ligneASupprimer = lignes.first(where: { $0.id?.$aliment.id == alimentID }) else {
            throw RepasError.noLigne
        }
        let lignesRestantes = lignes.filter { $0.id?.$aliment.id != alimentID }

        let repasSupprime = try await req.db.transaction { db -> Bool in
            try await ligneASupprimer.delete(on: db)

            if lignesRestantes.isEmpty {
                try await repas.delete(on: db)
                return true
            }

            var calories = 0.0
            var proteines = 0.0
            var glucides = 0.0
            var lipides = 0.0
            for ligne in lignesRestantes {
                guard let aliment = ligne.id?.$aliment.value else { continue }
                let facteur = ligne.quantiteGrammes / 100
                calories += aliment.calories100g * facteur
                proteines += aliment.proteines100g * facteur
                glucides += aliment.glucides100g * facteur
                lipides += aliment.lipides100g * facteur
            }
            repas.caloriesTotales = Int(calories.rounded())
            repas.proteinesTotales = proteines
            repas.glucidesTotaux = glucides
            repas.lipidesTotaux = lipides
            try await repas.update(on: db)
            return false
        }

        if repasSupprime {
            return Response(status: .noContent)
        }
        let repasMisAJour = try await charger(try repas.requireID(), on: req.db)
        return try await repasMisAJour.toDTO().encodeResponse(for: req)
    }

    private func fetchRepas(_ req: Request) async throws -> Repas {
        let payload = try req.auth.require(UtilisateurPayload.self)

        guard let id = req.parameters.get("repasID", as: UUID.self) else {
            throw RepasError.invalidID
        }
        let repas = try await charger(id, on: req.db)

        guard repas.$utilisateur.id == payload.id else {
            throw RepasError.noRepas
        }
        return repas
    }

    private func charger(_ id: UUID, on db: any Database) async throws -> Repas {
        guard let repas = try await Repas.query(on: db)
            .filter(\.$id == id)
            .with(\.$lignes, { ligne in ligne.with(\.$id.$aliment) })
            .first() else {
            throw RepasError.noRepas
        }
        return repas
    }
}
