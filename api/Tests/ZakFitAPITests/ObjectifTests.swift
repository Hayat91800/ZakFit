@testable import ZakFitAPI
import XCTVapor

final class ObjectifTests: XCTestCase {

    func testListObjectivesOfNewUserReturnsEmptyList() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "objectifs", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertTrue(try res.content.decode([ObjectifResponseDTO].self).isEmpty)
            }
        }
    }

    func testCreateObjectiveReturnsObjective() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "objectifs", token: compte.token,
                body: CreateObjectifDTO(
                    modeCalcul: .personnalise, caloriesJournalieres: 2200,
                    seancesParSemaine: 4, dureeSeanceMinutes: 45, caloriesBruleesJour: 400
                )
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let objectif = try res.content.decode(ObjectifResponseDTO.self)
                XCTAssertEqual(objectif.modeCalcul, .personnalise)
                XCTAssertEqual(objectif.caloriesJournalieres, 2200)
                XCTAssertEqual(objectif.seancesParSemaine, 4)
                XCTAssertEqual(objectif.dureeSeanceMinutes, 45)
                XCTAssertEqual(objectif.caloriesBruleesJour, 400)
            }
        }
    }

    func testCreateObjectiveWithOnlyCaloriesIsAccepted() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "objectifs", token: compte.token,
                body: CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 1900)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let objectif = try res.content.decode(ObjectifResponseDTO.self)
                XCTAssertNil(objectif.seancesParSemaine)
                XCTAssertNil(objectif.dureeSeanceMinutes)
                XCTAssertNil(objectif.caloriesBruleesJour)
            }
        }
    }

    func testCreateObjectiveAddsNotification() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "objectifs", token: compte.token,
                body: CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2200)
            ) { _ in }

            try await envoyer(app, .GET, "notifications", token: compte.token) { res in
                let messages = try res.content.decode([NotificationResponseDTO].self).map(\.message)
                // Message de bienvenue + message d'objectif
                XCTAssertEqual(messages.count, 2)
                XCTAssertTrue(messages.contains { $0.contains("2200 kcal") })
            }
        }
    }

    func testCreateObjectiveWithInvalidValuesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let corpsInvalides: [CreateObjectifDTO] = [
                CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 0),
                CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: -100),
                CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2000, seancesParSemaine: 0),
                CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2000, seancesParSemaine: 15),
                CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2000, dureeSeanceMinutes: 0),
                CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2000, caloriesBruleesJour: -1),
            ]
            for corps in corpsInvalides {
                try await envoyer(app, .POST, "objectifs", token: compte.token, body: corps) { res in
                    XCTAssertEqual(res.status, .badRequest)
                }
            }
        }
    }

    func testCreateObjectiveWithUnknownModeReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "objectifs", token: compte.token,
                body: ObjectifBody(modeCalcul: "MANUEL", caloriesJournalieres: 2000)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testCreateObjectiveWithMissingCaloriesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "objectifs", token: compte.token, body: ObjectifBody(modeCalcul: "AUTOMATIQUE")
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testCurrentObjectiveWithoutObjectiveReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "objectifs/courant", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
                XCTAssertEqual(try raison(res), "Aucun objectif défini.")
            }
        }
    }

    func testCurrentObjectiveIsTheLatestAndHistoryKeepsAllInOrder() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "objectifs", token: compte.token,
                body: CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2000)
            ) { _ in }
            try await Task.sleep(for: .seconds(1.1))
            try await envoyer(
                app, .POST, "objectifs", token: compte.token,
                body: CreateObjectifDTO(modeCalcul: .personnalise, caloriesJournalieres: 2400)
            ) { _ in }

            try await envoyer(app, .GET, "objectifs/courant", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(try res.content.decode(ObjectifResponseDTO.self).caloriesJournalieres, 2400)
            }
           
            try await envoyer(app, .GET, "objectifs", token: compte.token) { res in
                let calories = try res.content.decode([ObjectifResponseDTO].self).map(\.caloriesJournalieres)
                XCTAssertEqual(calories, [2000, 2400])
            }
        }
    }

    func testObjectivesAreNotSharedBetweenUsers() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")

            try await envoyer(
                app, .POST, "objectifs", token: camille.token,
                body: CreateObjectifDTO(modeCalcul: .automatique, caloriesJournalieres: 2000)
            ) { _ in }

            try await envoyer(app, .GET, "objectifs", token: alex.token) { res in
                XCTAssertTrue(try res.content.decode([ObjectifResponseDTO].self).isEmpty)
            }
            try await envoyer(app, .GET, "objectifs/courant", token: alex.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }
}
