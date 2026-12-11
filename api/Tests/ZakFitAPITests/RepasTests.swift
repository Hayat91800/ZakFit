@testable import ZakFitAPI
import Fluent
import XCTVapor

final class RepasTests: XCTestCase {

    private func lister(_ app: Application, token: String, chemin: String = "repas") async throws -> [RepasResponseDTO] {
        var repas: [RepasResponseDTO] = []
        try await envoyer(app, .GET, chemin, token: token) { res in
            XCTAssertEqual(res.status, .ok)
            repas = try res.content.decode([RepasResponseDTO].self)
        }
        return repas
    }

    func testCreateMealComputesTotalsFromFoodsPer100g() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poulet = try await alimentCommun(app, token: compte.token, recherche: "Poulet")
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")

            let repas = try await creerRepas(
                app, token: compte.token, type: .diner,
                date: dateISO("2026-12-01T19:00:00Z"),
                lignes: [(poulet, 200), (banane, 100)]
            )

            XCTAssertEqual(repas.type, .diner)
            XCTAssertEqual(repas.lignes.count, 2)
            XCTAssertEqual(repas.calories, 419)
            XCTAssertEqual(repas.proteines, 63.1, accuracy: 0.01)
            XCTAssertEqual(repas.glucides, 22.8, accuracy: 0.01)
            XCTAssertEqual(repas.lipides, 7.5, accuracy: 0.01)
            let quantites = Dictionary(uniqueKeysWithValues: repas.lignes.map { ($0.aliment.id, $0.quantiteGrammes) })
            XCTAssertEqual(quantites[poulet.id], 200)
            XCTAssertEqual(quantites[banane.id], 100)
        }
    }

    func testCreateMealAcceptsOwnCustomFood() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let granola = try await creerAlimentPerso(app, token: compte.token, nom: "Granola maison", calories: 400)

            let repas = try await creerRepas(app, token: compte.token, type: .petitDejeuner, lignes: [(granola, 50)])
            XCTAssertEqual(repas.calories, 200)
        }
    }

    func testCreateMealWithUnknownTypeReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")

            try await envoyer(
                app, .POST, "repas", token: compte.token,
                body: RepasBody(
                    type: "BRUNCH", date: dateISO("2026-12-01T12:00:00Z"),
                    lignes: [CreateLigneRepasDTO(alimentID: banane.id, quantiteGrammes: 100)]
                )
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testCreateMealWithoutLinesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "repas", token: compte.token,
                body: CreateRepasDTO(type: .dejeuner, date: dateISO("2026-12-01T12:00:00Z"), lignes: [])
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testCreateMealWithInvalidQuantityReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")

            for quantite in [0.0, -50.0] {
                try await envoyer(
                    app, .POST, "repas", token: compte.token,
                    body: CreateRepasDTO(
                        type: .dejeuner, date: dateISO("2026-12-01T12:00:00Z"),
                        lignes: [CreateLigneRepasDTO(alimentID: banane.id, quantiteGrammes: quantite)]
                    )
                ) { res in
                    XCTAssertEqual(res.status, .badRequest)
                }
            }
        }
    }

    func testCreateMealWithMissingDateReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")

            try await envoyer(
                app, .POST, "repas", token: compte.token,
                body: RepasBody(type: "DEJEUNER", lignes: [CreateLigneRepasDTO(alimentID: banane.id, quantiteGrammes: 100)])
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testCreateMealWithSameFoodTwiceReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")

            try await envoyer(
                app, .POST, "repas", token: compte.token,
                body: CreateRepasDTO(
                    type: .dejeuner, date: dateISO("2026-12-01T12:00:00Z"),
                    lignes: [
                        CreateLigneRepasDTO(alimentID: banane.id, quantiteGrammes: 100),
                        CreateLigneRepasDTO(alimentID: banane.id, quantiteGrammes: 50),
                    ]
                )
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(try raison(res), "Un aliment ne peut apparaître qu'une fois dans un repas.")
            }
        }
    }

    func testCreateMealWithUnknownFoodReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "repas", token: compte.token,
                body: CreateRepasDTO(
                    type: .dejeuner, date: dateISO("2026-12-01T12:00:00Z"),
                    lignes: [CreateLigneRepasDTO(alimentID: UUID(), quantiteGrammes: 100)]
                )
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(try raison(res), "Un des aliments n'existe pas ou n'est pas accessible.")
            }
        }
    }

    func testCreateMealWithCustomFoodOfAnotherUserReturnsBadRequest() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let granolaAlex = try await creerAlimentPerso(app, token: alex.token, nom: "Granola d'Alex")

            try await envoyer(
                app, .POST, "repas", token: camille.token,
                body: CreateRepasDTO(
                    type: .dejeuner, date: dateISO("2026-12-01T12:00:00Z"),
                    lignes: [CreateLigneRepasDTO(alimentID: granolaAlex.id, quantiteGrammes: 100)]
                )
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testListMealsReturnsOnlyOwnMealsNewestFirst() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let banane = try await alimentCommun(app, token: camille.token, recherche: "Banane")
            try await creerRepas(app, token: camille.token, type: .petitDejeuner, date: dateISO("2026-12-01T08:00:00Z"), lignes: [(banane, 100)])
            try await creerRepas(app, token: camille.token, type: .diner, date: dateISO("2026-12-02T19:00:00Z"), lignes: [(banane, 100)])
            try await creerRepas(app, token: alex.token, lignes: [(banane, 100)])

            let repas = try await lister(app, token: camille.token)
            XCTAssertEqual(repas.map(\.type), [.diner, .petitDejeuner])
        }
    }

    func testListMealsOfNewUserReturnsEmptyList() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let repas = try await lister(app, token: compte.token)
            XCTAssertTrue(repas.isEmpty)
        }
    }

    func testListMealsFiltersByDay() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            try await creerRepas(app, token: compte.token, type: .dejeuner, date: dateISO("2026-12-01T12:00:00Z"), lignes: [(banane, 100)])
            try await creerRepas(app, token: compte.token, type: .diner, date: dateISO("2026-12-02T12:00:00Z"), lignes: [(banane, 100)])

            let repas = try await lister(app, token: compte.token, chemin: "repas?date=2026-12-01T12:00:00Z")
            XCTAssertEqual(repas.map(\.type), [.dejeuner])
        }
    }

    func testListMealsFiltersByPeriod() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            try await creerRepas(app, token: compte.token, type: .petitDejeuner, date: dateISO("2026-12-01T12:00:00Z"), lignes: [(banane, 100)])
            try await creerRepas(app, token: compte.token, type: .dejeuner, date: dateISO("2026-12-02T12:00:00Z"), lignes: [(banane, 100)])
            try await creerRepas(app, token: compte.token, type: .diner, date: dateISO("2026-12-03T12:00:00Z"), lignes: [(banane, 100)])

            let depuis = try await lister(app, token: compte.token, chemin: "repas?debut=2026-12-02T12:00:00Z")
            XCTAssertEqual(depuis.map(\.type), [.diner, .dejeuner])

            let jusqua = try await lister(app, token: compte.token, chemin: "repas?fin=2026-12-02T12:00:00Z")
            XCTAssertEqual(jusqua.map(\.type), [.dejeuner, .petitDejeuner])

            let entre = try await lister(
                app, token: compte.token,
                chemin: "repas?debut=2026-12-02T12:00:00Z&fin=2026-12-02T12:00:00Z"
            )
            XCTAssertEqual(entre.map(\.type), [.dejeuner])
        }
    }

    func testShowMealReturnsMealWithLines() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let repas = try await creerRepas(app, token: compte.token, lignes: [(banane, 150)])

            try await envoyer(app, .GET, "repas/\(repas.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                let lu = try res.content.decode(RepasResponseDTO.self)
                XCTAssertEqual(lu.id, repas.id)
                XCTAssertEqual(lu.lignes.count, 1)
                XCTAssertEqual(lu.lignes.first?.aliment.nom, "Banane")
                XCTAssertEqual(lu.lignes.first?.quantiteGrammes, 150)
            }
        }
    }

    func testShowUnknownMealReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "repas/\(UUID())", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testShowMealWithMalformedIDReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "repas/pas-un-uuid", token: compte.token) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testShowMealOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let banane = try await alimentCommun(app, token: alex.token, recherche: "Banane")
            let repasAlex = try await creerRepas(app, token: alex.token, lignes: [(banane, 100)])

            try await envoyer(app, .GET, "repas/\(repasAlex.id)", token: camille.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteMealReturnsNoContentAndKeepsFoods() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let repas = try await creerRepas(app, token: compte.token, lignes: [(banane, 100)])

            try await envoyer(app, .DELETE, "repas/\(repas.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .noContent)
            }
            try await envoyer(app, .GET, "repas/\(repas.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            // Les lignes sont supprimées avec le repas, pas l'aliment.
            let lignes = try await LigneRepas.query(on: app.db).count()
            XCTAssertEqual(lignes, 0)
            let existant = try await Aliment.find(banane.id, on: app.db)
            XCTAssertNotNil(existant)
        }
    }

    func testDeleteUnknownMealReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .DELETE, "repas/\(UUID())", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteMealOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let banane = try await alimentCommun(app, token: alex.token, recherche: "Banane")
            let repasAlex = try await creerRepas(app, token: alex.token, lignes: [(banane, 100)])

            try await envoyer(app, .DELETE, "repas/\(repasAlex.id)", token: camille.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            let repas = try await lister(app, token: alex.token)
            XCTAssertEqual(repas.count, 1)
        }
    }

    func testDeleteLineRecomputesTotalsOfRemainingLines() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poulet = try await alimentCommun(app, token: compte.token, recherche: "Poulet")
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let repas = try await creerRepas(app, token: compte.token, lignes: [(poulet, 200), (banane, 100)])

            try await envoyer(app, .DELETE, "repas/\(repas.id)/lignes/\(banane.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                let misAJour = try res.content.decode(RepasResponseDTO.self)
                XCTAssertEqual(misAJour.lignes.map(\.aliment.id), [poulet.id])
                XCTAssertEqual(misAJour.calories, 330)
                XCTAssertEqual(misAJour.proteines, 62, accuracy: 0.01)
                XCTAssertEqual(misAJour.glucides, 0, accuracy: 0.01)
                XCTAssertEqual(misAJour.lipides, 7.2, accuracy: 0.01)
            }
        }
    }

    func testDeleteLastLineDeletesMeal() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let repas = try await creerRepas(app, token: compte.token, lignes: [(banane, 100)])

            try await envoyer(app, .DELETE, "repas/\(repas.id)/lignes/\(banane.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .noContent)
            }
            try await envoyer(app, .GET, "repas/\(repas.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteLineOfFoodNotInMealReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poulet = try await alimentCommun(app, token: compte.token, recherche: "Poulet")
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let repas = try await creerRepas(app, token: compte.token, lignes: [(poulet, 200)])

            try await envoyer(app, .DELETE, "repas/\(repas.id)/lignes/\(banane.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
                XCTAssertEqual(try raison(res), "Cet aliment n'est pas dans ce repas.")
            }
        }
    }

    func testDeleteLineWithMalformedFoodIDReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")
            let repas = try await creerRepas(app, token: compte.token, lignes: [(banane, 100)])

            try await envoyer(app, .DELETE, "repas/\(repas.id)/lignes/pas-un-uuid", token: compte.token) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testDeleteLineOfUnknownMealReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .DELETE, "repas/\(UUID())/lignes/\(UUID())", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteLineOfMealOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let banane = try await alimentCommun(app, token: alex.token, recherche: "Banane")
            let repasAlex = try await creerRepas(app, token: alex.token, lignes: [(banane, 100)])

            try await envoyer(app, .DELETE, "repas/\(repasAlex.id)/lignes/\(banane.id)", token: camille.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }
}
