@testable import ZakFitAPI
import XCTVapor

final class AlimentTests: XCTestCase {

    private func lister(_ app: Application, token: String, chemin: String = "aliments") async throws -> [AlimentResponseDTO] {
        var aliments: [AlimentResponseDTO] = []
        try await envoyer(app, .GET, chemin, token: token) { res in
            XCTAssertEqual(res.status, .ok)
            aliments = try res.content.decode([AlimentResponseDTO].self)
        }
        return aliments
    }

    func testListFoodsReturnsCommonFoods() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let aliments = try await lister(app, token: compte.token)
            XCTAssertTrue(aliments.map(\.nom).contains("Banane"))
            XCTAssertTrue(aliments.allSatisfy { !$0.estPersonnalise && $0.idCreateur == nil })
        }
    }

    func testListFoodsIncludesOwnCustomFood() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerAlimentPerso(app, token: compte.token, nom: "Granola maison")

            let aliments = try await lister(app, token: compte.token)
            XCTAssertTrue(aliments.map(\.nom).contains("Granola maison"))
        }
    }

    func testListFoodsExcludesCustomFoodsOfOtherUsers() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            try await creerAlimentPerso(app, token: alex.token, nom: "Granola d'Alex")

            let aliments = try await lister(app, token: camille.token)
            XCTAssertFalse(aliments.map(\.nom).contains("Granola d'Alex"))
        }
    }

    func testSearchFoodsFiltersByPartialName() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let aliments = try await lister(app, token: compte.token, chemin: "aliments?recherche=banan")
            XCTAssertEqual(aliments.map(\.nom), ["Banane"])
        }
    }

    func testSearchFoodsFindsOwnCustomFood() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerAlimentPerso(app, token: compte.token, nom: "Granola maison")

            let aliments = try await lister(app, token: compte.token, chemin: "aliments?recherche=granola")
            XCTAssertEqual(aliments.map(\.nom), ["Granola maison"])
        }
    }

    func testSearchFoodsWithoutMatchReturnsEmptyList() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let aliments = try await lister(app, token: compte.token, chemin: "aliments?recherche=zzzzzz")
            XCTAssertTrue(aliments.isEmpty)
        }
    }

    func testSearchFoodsWithEmptySearchReturnsAllFoods() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let tous = try await lister(app, token: compte.token)
            let recherche = try await lister(app, token: compte.token, chemin: "aliments?recherche=")
            XCTAssertEqual(recherche.count, tous.count)
        }
    }

    func testCreateFoodReturnsCustomFoodOwnedByUser() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let aliment = try await creerAlimentPerso(app, token: compte.token, nom: "Granola maison", calories: 450)
            XCTAssertEqual(aliment.nom, "Granola maison")
            XCTAssertEqual(aliment.calories100g, 450)
            XCTAssertTrue(aliment.estPersonnalise)
            XCTAssertEqual(aliment.idCreateur, compte.utilisateur.id)
        }
    }

    func testCreateFoodWithInvalidValuesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let corpsInvalides: [CreateAlimentDTO] = [
                CreateAlimentDTO(nom: "", calories100g: 100, proteines100g: 1, glucides100g: 1, lipides100g: 1),
                CreateAlimentDTO(nom: "Test", calories100g: -1, proteines100g: 1, glucides100g: 1, lipides100g: 1),
                CreateAlimentDTO(nom: "Test", calories100g: 100, proteines100g: -1, glucides100g: 1, lipides100g: 1),
                CreateAlimentDTO(nom: "Test", calories100g: 100, proteines100g: 1, glucides100g: -1, lipides100g: 1),
                CreateAlimentDTO(nom: "Test", calories100g: 100, proteines100g: 1, glucides100g: 1, lipides100g: -1),
            ]
            for corps in corpsInvalides {
                try await envoyer(app, .POST, "aliments", token: compte.token, body: corps) { res in
                    XCTAssertEqual(res.status, .badRequest)
                }
            }
        }
    }

    func testCreateFoodWithMissingFieldReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            struct SansCalories: Content { var nom: String }

            try await envoyer(app, .POST, "aliments", token: compte.token, body: SansCalories(nom: "Test")) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testDeleteOwnCustomFoodReturnsNoContent() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let aliment = try await creerAlimentPerso(app, token: compte.token)

            try await envoyer(app, .DELETE, "aliments/\(aliment.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .noContent)
            }
            let aliments = try await lister(app, token: compte.token)
            XCTAssertFalse(aliments.map(\.id).contains(aliment.id))
        }
    }

    func testDeleteCommonFoodReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let banane = try await alimentCommun(app, token: compte.token, recherche: "Banane")

            try await envoyer(app, .DELETE, "aliments/\(banane.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteCustomFoodOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let aliment = try await creerAlimentPerso(app, token: alex.token)

            try await envoyer(app, .DELETE, "aliments/\(aliment.id)", token: camille.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            // L'aliment d'Alex existe toujours.
            let aliments = try await lister(app, token: alex.token)
            XCTAssertTrue(aliments.map(\.id).contains(aliment.id))
        }
    }

    func testDeleteUnknownFoodReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .DELETE, "aliments/\(UUID())", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteFoodWithMalformedIDReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .DELETE, "aliments/pas-un-uuid", token: compte.token) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testDeleteFoodUsedInMealReturnsConflict() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let aliment = try await creerAlimentPerso(app, token: compte.token)
            try await creerRepas(app, token: compte.token, lignes: [(aliment, 100)])

            try await envoyer(app, .DELETE, "aliments/\(aliment.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .conflict)
                XCTAssertEqual(
                    try raison(res),
                    "Impossible de supprimer cet aliment : il est utilisé dans un repas."
                )
            }
        }
    }
}
