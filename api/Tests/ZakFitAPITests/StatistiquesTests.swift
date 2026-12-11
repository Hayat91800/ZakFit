@testable import ZakFitAPI
import XCTVapor

// Tests des trois routes /statistiques, qui utilisent des requêtes SQL écrites en dur.
final class StatistiquesTests: XCTestCase {

    private func bilanRepas(_ app: Application, token: String, chemin: String) async throws -> BilanRepasDTO {
        var bilan: BilanRepasDTO?
        try await envoyer(app, .GET, chemin, token: token) { res in
            XCTAssertEqual(res.status, .ok)
            bilan = try res.content.decode(BilanRepasDTO.self)
        }
        return try XCTUnwrap(bilan)
    }

    private func bilanActivites(_ app: Application, token: String, chemin: String) async throws -> BilanActivitesDTO {
        var bilan: BilanActivitesDTO?
        try await envoyer(app, .GET, chemin, token: token) { res in
            XCTAssertEqual(res.status, .ok)
            bilan = try res.content.decode(BilanActivitesDTO.self)
        }
        return try XCTUnwrap(bilan)
    }

    private func alimentsFrequents(_ app: Application, token: String, chemin: String) async throws -> [AlimentFrequentDTO] {
        var aliments: [AlimentFrequentDTO] = []
        try await envoyer(app, .GET, chemin, token: token) { res in
            XCTAssertEqual(res.status, .ok)
            aliments = try res.content.decode([AlimentFrequentDTO].self)
        }
        return aliments
    }

    // MARK: - Bilan des repas

    func testMealSummaryTotalsTheDayAndGroupsByMealType() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poulet = try await alimentCommun(app, token: compte.token, recherche: "Poulet")
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let granola = try await creerAlimentPerso(app, token: compte.token, nom: "Granola maison", calories: 400)

            try await creerRepas(
                app, token: compte.token, type: .diner, date: dateISO("2026-12-01T19:00:00Z"),
                lignes: [(poulet, 200), (banane, 100)]
            )
            try await creerRepas(
                app, token: compte.token, type: .petitDejeuner, date: dateISO("2026-12-01T08:00:00Z"),
                lignes: [(granola, 50)]
            )
            // Un repas d'un autre jour : il ne doit pas être compté.
            try await creerRepas(
                app, token: compte.token, type: .dejeuner, date: dateISO("2026-12-02T12:00:00Z"),
                lignes: [(banane, 100)]
            )

            let bilan = try await bilanRepas(app, token: compte.token, chemin: "statistiques/repas?date=2026-12-01T12:00:00Z")

            XCTAssertEqual(bilan.calories, 619)
            XCTAssertEqual(bilan.proteines, 68.1, accuracy: 0.01)
            XCTAssertEqual(bilan.glucides, 52.8, accuracy: 0.01)
            XCTAssertEqual(bilan.lipides, 15.0, accuracy: 0.01)
            XCTAssertEqual(bilan.parType.count, 2)
            let diner = try XCTUnwrap(bilan.parType.first { $0.type == .diner })
            XCTAssertEqual(diner.calories, 419)
            let petitDejeuner = try XCTUnwrap(bilan.parType.first { $0.type == .petitDejeuner })
            XCTAssertEqual(petitDejeuner.calories, 200)
        }
    }

    func testMealSummaryOfEmptyDayIsZero() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let bilan = try await bilanRepas(app, token: compte.token, chemin: "statistiques/repas?date=2026-12-01T12:00:00Z")

            XCTAssertEqual(bilan.calories, 0)
            XCTAssertEqual(bilan.proteines, 0)
            XCTAssertTrue(bilan.parType.isEmpty)
        }
    }

    func testMealSummaryOnlyCountsOwnMeals() async throws {
        try await withApp { app in
            let camille = try await inscrire(app)
            let autre = try await inscrire(app, prenom: "Lucas", nom: "Martin", email: "lucas@example.com")
            let banane = try await alimentCommun(app, token: camille.token, recherche: "Banane")
            try await creerRepas(app, token: camille.token, lignes: [(banane, 100)])

            let bilan = try await bilanRepas(app, token: autre.token, chemin: "statistiques/repas?date=2026-12-01T12:00:00Z")

            XCTAssertEqual(bilan.calories, 0)
            XCTAssertTrue(bilan.parType.isEmpty)
        }
    }

    // MARK: - Bilan des activités

    func testActivitySummaryGroupsByTypeOverThePeriod() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerActivite(app, token: compte.token, type: "CARDIO", nom: "Course", dureeMinutes: 30, caloriesBrulees: 300, date: dateISO("2026-12-01T12:00:00Z"))
            try await creerActivite(app, token: compte.token, type: "CARDIO", nom: "Vélo", dureeMinutes: 45, caloriesBrulees: 400, date: dateISO("2026-12-02T12:00:00Z"))
            try await creerActivite(app, token: compte.token, type: "YOGA", nom: "Yoga du soir", dureeMinutes: 60, caloriesBrulees: 150, date: dateISO("2026-12-03T12:00:00Z"))
            try await creerActivite(app, token: compte.token, type: "MARCHE", nom: "Balade", dureeMinutes: 15, caloriesBrulees: 60, date: dateISO("2026-12-03T18:00:00Z"))
            // Une activité hors période : elle ne doit pas être comptée.
            try await creerActivite(app, token: compte.token, type: "CARDIO", nom: "Natation", dureeMinutes: 90, caloriesBrulees: 700, date: dateISO("2026-12-10T12:00:00Z"))

            let bilan = try await bilanActivites(
                app, token: compte.token,
                chemin: "statistiques/activites?debut=2026-12-01T12:00:00Z&fin=2026-12-03T12:00:00Z"
            )

            XCTAssertEqual(bilan.seances, 4)
            XCTAssertEqual(bilan.minutes, 150)
            XCTAssertEqual(bilan.calories, 910)
            XCTAssertEqual(bilan.parType.count, 3)
            // Triés par minutes décroissantes : CARDIO (75), YOGA (60), MARCHE (15).
            XCTAssertEqual(bilan.parType.map(\.type), ["CARDIO", "YOGA", "MARCHE"])
            XCTAssertEqual(bilan.parType[0].seances, 2)
            XCTAssertEqual(bilan.parType[0].minutes, 75)
            XCTAssertEqual(bilan.parType[0].calories, 700)
        }
    }

    func testActivitySummaryOnlyCountsOwnActivities() async throws {
        try await withApp { app in
            let camille = try await inscrire(app)
            let autre = try await inscrire(app, prenom: "Lucas", nom: "Martin", email: "lucas@example.com")
            try await creerActivite(app, token: camille.token)

            let bilan = try await bilanActivites(
                app, token: autre.token,
                chemin: "statistiques/activites?debut=2026-12-01T12:00:00Z&fin=2026-12-01T12:00:00Z"
            )

            XCTAssertEqual(bilan.seances, 0)
            XCTAssertEqual(bilan.minutes, 0)
            XCTAssertTrue(bilan.parType.isEmpty)
        }
    }

    // MARK: - Aliments les plus consommés

    func testMostEatenFoodsAreRankedByTotalQuantity() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poulet = try await alimentCommun(app, token: compte.token, recherche: "Poulet")
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let granola = try await creerAlimentPerso(app, token: compte.token, nom: "Granola maison", calories: 400)

            try await creerRepas(app, token: compte.token, date: dateISO("2026-12-01T12:00:00Z"), lignes: [(poulet, 200), (banane, 100)])
            try await creerRepas(app, token: compte.token, date: dateISO("2026-12-02T12:00:00Z"), lignes: [(poulet, 100), (granola, 50)])

            let aliments = try await alimentsFrequents(
                app, token: compte.token,
                chemin: "statistiques/aliments?debut=2026-12-01T12:00:00Z&fin=2026-12-02T12:00:00Z"
            )

            XCTAssertEqual(aliments.count, 3)
            XCTAssertEqual(aliments[0].nom, poulet.nom)
            XCTAssertEqual(aliments[0].nombreRepas, 2)
            XCTAssertEqual(aliments[0].quantiteGrammes, 300, accuracy: 0.01)
            XCTAssertEqual(aliments[1].nom, banane.nom)
            XCTAssertEqual(aliments[1].quantiteGrammes, 100, accuracy: 0.01)
            XCTAssertEqual(aliments[2].nom, "Granola maison")
        }
    }

    func testMostEatenFoodsReturnsEmptyListWithoutMeals() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let aliments = try await alimentsFrequents(
                app, token: compte.token,
                chemin: "statistiques/aliments?debut=2026-12-01T12:00:00Z&fin=2026-12-02T12:00:00Z"
            )

            XCTAssertTrue(aliments.isEmpty)
        }
    }

    // MARK: - Sécurité

    func testStatisticsRoutesWithoutTokenReturnUnauthorized() async throws {
        try await withApp { app in
            for chemin in ["statistiques/repas", "statistiques/activites", "statistiques/aliments"] {
                try await envoyer(app, .GET, chemin) { res in
                    XCTAssertEqual(res.status, .unauthorized, chemin)
                }
            }
        }
    }
}
