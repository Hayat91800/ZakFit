import Fluent
import SQLKit
import Vapor

struct StatistiquesController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let statistiques = routes.grouped("statistiques").grouped(JWTMiddleware())
        statistiques.get("repas", use: bilanRepas)
        statistiques.get("activites", use: bilanActivites)
        statistiques.get("aliments", use: alimentsFrequents)
    }

   
    private func sql(_ req: Request) throws -> any SQLDatabase {
        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "La base de données ne gère pas le SQL.")
        }
        return sql
    }

    private func periode(debut: Date?, fin: Date?) -> (debut: Date, finExclue: Date) {
        let calendrier = Calendar.current
        let dernierJour = calendrier.startOfDay(for: fin ?? Date())
        let premierJour = calendrier.startOfDay(
            for: debut ?? (calendrier.date(byAdding: .day, value: -30, to: dernierJour) ?? dernierJour)
        )
        let lendemain = calendrier.date(byAdding: .day, value: 1, to: dernierJour) ?? dernierJour
        return (premierJour, lendemain)
    }

    func bilanRepas(req: Request) async throws -> BilanRepasDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let params = try req.query.decode(StatistiqueQueryDTO.self)
        let calendrier = Calendar.current

        let debut = calendrier.startOfDay(for: params.date ?? Date())
        let lendemain = calendrier.date(byAdding: .day, value: 1, to: debut) ?? debut

        let lignes = try await sql(req).raw("""
            SELECT
                type_repas AS type,
                CAST(SUM(calories_totales) AS SIGNED) AS calories,
                SUM(proteines_totales) AS proteines,
                SUM(glucides_totaux) AS glucides,
                SUM(lipides_totaux) AS lipides
            FROM repas
            WHERE id_utilisateur = \(bind: payload.id)
              AND date_repas >= \(bind: debut)
              AND date_repas < \(bind: lendemain)
            GROUP BY type_repas
            ORDER BY type_repas
            """).all(decoding: BilanRepasTypeDTO.self)

        return BilanRepasDTO(
            date: debut,
            calories: lignes.reduce(0) { $0 + $1.calories },
            proteines: lignes.reduce(0) { $0 + $1.proteines },
            glucides: lignes.reduce(0) { $0 + $1.glucides },
            lipides: lignes.reduce(0) { $0 + $1.lipides },
            parType: lignes
        )
    }

    func bilanActivites(req: Request) async throws -> BilanActivitesDTO {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let params = try req.query.decode(StatistiqueQueryDTO.self)
        let (debut, finExclue) = periode(debut: params.debut, fin: params.fin)

        let lignes = try await sql(req).raw("""
            SELECT
                t.nom_type_activite AS type,
                COUNT(*) AS seances,
                CAST(SUM(a.duree_minutes) AS SIGNED) AS minutes,
                CAST(SUM(a.calories_brulees) AS SIGNED) AS calories
            FROM activite a
            INNER JOIN type_activite t ON t.id_type_activite = a.id_type_activite
            WHERE a.id_utilisateur = \(bind: payload.id)
              AND a.date_activite >= \(bind: debut)
              AND a.date_activite < \(bind: finExclue)
            GROUP BY t.nom_type_activite
            ORDER BY minutes DESC
            """).all(decoding: BilanActiviteTypeDTO.self)

        return BilanActivitesDTO(
            debut: debut,
            fin: Calendar.current.date(byAdding: .day, value: -1, to: finExclue) ?? finExclue,
            seances: lignes.reduce(0) { $0 + $1.seances },
            minutes: lignes.reduce(0) { $0 + $1.minutes },
            calories: lignes.reduce(0) { $0 + $1.calories },
            parType: lignes
        )
    }

    func alimentsFrequents(req: Request) async throws -> [AlimentFrequentDTO] {
        let payload = try req.auth.require(UtilisateurPayload.self)
        let params = try req.query.decode(StatistiqueQueryDTO.self)
        let (debut, finExclue) = periode(debut: params.debut, fin: params.fin)

        return try await sql(req).raw("""
            SELECT
                al.nom_aliment AS nom,
                COUNT(*) AS nombreRepas,
                SUM(l.quantite_grammes) AS quantiteGrammes
            FROM ligne_repas l
            INNER JOIN repas r ON r.id_repas = l.id_repas
            INNER JOIN aliment al ON al.id_aliment = l.id_aliment
            WHERE r.id_utilisateur = \(bind: payload.id)
              AND r.date_repas >= \(bind: debut)
              AND r.date_repas < \(bind: finExclue)
            GROUP BY al.id_aliment, al.nom_aliment
            ORDER BY quantiteGrammes DESC
            LIMIT 5
            """).all(decoding: AlimentFrequentDTO.self)
    }
}
