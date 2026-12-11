@testable import ZakFitAPI
import XCTVapor

final class ActiviteTests: XCTestCase {

    private func lister(_ app: Application, token: String, chemin: String = "activites") async throws -> [ActiviteResponseDTO] {
        var activites: [ActiviteResponseDTO] = []
        try await envoyer(app, .GET, chemin, token: token) { res in
            XCTAssertEqual(res.status, .ok)
            activites = try res.content.decode([ActiviteResponseDTO].self)
        }
        return activites
    }

    private func creerTroisActivites(_ app: Application, token: String) async throws {
        try await creerActivite(app, token: token, type: "CARDIO", nom: "Course", dureeMinutes: 30, caloriesBrulees: 300, date: dateISO("2026-12-01T12:00:00Z"))
        try await creerActivite(app, token: token, type: "YOGA", nom: "Yoga du soir", dureeMinutes: 60, caloriesBrulees: 150, date: dateISO("2026-12-02T12:00:00Z"))
        try await creerActivite(app, token: token, type: "MARCHE", nom: "Balade", dureeMinutes: 15, caloriesBrulees: 60, date: dateISO("2026-12-03T12:00:00Z"))
    }

    func testCreateActivityReturnsActivity() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let activite = try await creerActivite(
                app, token: compte.token, type: "YOGA", nom: "Yoga du matin",
                dureeMinutes: 45, caloriesBrulees: 120, date: dateISO("2026-12-01T07:30:00Z")
            )
            XCTAssertEqual(activite.type, "YOGA")
            XCTAssertEqual(activite.nom, "Yoga du matin")
            XCTAssertEqual(activite.dureeMinutes, 45)
            XCTAssertEqual(activite.caloriesBrulees, 120)
            XCTAssertEqual(activite.date, dateISO("2026-12-01T07:30:00Z"))
        }
    }

    func testCreateActivityWithoutCaloriesDefaultsToZero() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let activite = try await creerActivite(app, token: compte.token, caloriesBrulees: nil)
            XCTAssertEqual(activite.caloriesBrulees, 0)
        }
    }

    func testCreateActivityAcceptsTypeInLowerCase() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let activite = try await creerActivite(app, token: compte.token, type: "cardio")
            XCTAssertEqual(activite.type, "CARDIO")
        }
    }

    func testCreateActivityAddsEncouragementNotification() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerActivite(app, token: compte.token, nom: "Course", dureeMinutes: 30)

            try await envoyer(app, .GET, "notifications", token: compte.token) { res in
                let notifications = try res.content.decode([NotificationResponseDTO].self)
                // Message de bienvenue + message d'encouragement
                XCTAssertEqual(notifications.count, 2)
                let encouragement = notifications.first { $0.type == .messageEncouragement }
                XCTAssertNotNil(encouragement)
                XCTAssertTrue(encouragement?.message.contains("Course") ?? false)
            }
        }
    }

    func testCreateActivityWithUnknownTypeReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "activites", token: compte.token,
                body: CreateActiviteDTO(type: "NATATION", nom: "Piscine", dureeMinutes: 30, caloriesBrulees: nil, date: dateISO("2026-12-01T12:00:00Z"))
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(try raison(res), "Type d'activité inconnu (CARDIO, MUSCULATION, YOGA ou MARCHE).")
            }
        }
    }

    func testCreateActivityWithInvalidValuesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let date = dateISO("2026-12-01T12:00:00Z")
            let corpsInvalides: [CreateActiviteDTO] = [
                CreateActiviteDTO(type: "YOGA", nom: "Test", dureeMinutes: 0, caloriesBrulees: nil, date: date),
                CreateActiviteDTO(type: "YOGA", nom: "Test", dureeMinutes: -10, caloriesBrulees: nil, date: date),
                CreateActiviteDTO(type: "YOGA", nom: "", dureeMinutes: 30, caloriesBrulees: nil, date: date),
                CreateActiviteDTO(type: "", nom: "Test", dureeMinutes: 30, caloriesBrulees: nil, date: date),
                CreateActiviteDTO(type: "YOGA", nom: "Test", dureeMinutes: 30, caloriesBrulees: -5, date: date),
            ]
            for corps in corpsInvalides {
                try await envoyer(app, .POST, "activites", token: compte.token, body: corps) { res in
                    XCTAssertEqual(res.status, .badRequest)
                }
            }
        }
    }

    func testCreateActivityWithMissingDateReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "activites", token: compte.token,
                body: ActiviteBody(type: "YOGA", nom: "Test", dureeMinutes: 30)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testListActivitiesReturnsOnlyOwnActivitiesNewestFirst() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            try await creerTroisActivites(app, token: camille.token)
            try await creerActivite(app, token: alex.token, nom: "Activité d'Alex")

            let activites = try await lister(app, token: camille.token)
            XCTAssertEqual(activites.map(\.nom), ["Balade", "Yoga du soir", "Course"])
        }
    }

    func testListActivitiesOfNewUserReturnsEmptyList() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let activites = try await lister(app, token: compte.token)
            XCTAssertTrue(activites.isEmpty)
        }
    }

    func testListActivitiesFiltersByType() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerTroisActivites(app, token: compte.token)

            let activites = try await lister(app, token: compte.token, chemin: "activites?type=yoga")
            XCTAssertEqual(activites.map(\.nom), ["Yoga du soir"])
        }
    }

    func testListActivitiesWithUnknownTypeFilterReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "activites?type=natation", token: compte.token) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testListActivitiesFiltersByDuration() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerTroisActivites(app, token: compte.token)

            let auMoins30 = try await lister(app, token: compte.token, chemin: "activites?dureeMin=30")
            XCTAssertEqual(auMoins30.map(\.nom), ["Yoga du soir", "Course"])

            let auPlus30 = try await lister(app, token: compte.token, chemin: "activites?dureeMax=30")
            XCTAssertEqual(auPlus30.map(\.nom), ["Balade", "Course"])

            let entre = try await lister(app, token: compte.token, chemin: "activites?dureeMin=20&dureeMax=40")
            XCTAssertEqual(entre.map(\.nom), ["Course"])
        }
    }

    func testListActivitiesFiltersByPeriod() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerTroisActivites(app, token: compte.token)

            let depuis = try await lister(app, token: compte.token, chemin: "activites?debut=2026-12-02T12:00:00Z")
            XCTAssertEqual(depuis.map(\.nom), ["Balade", "Yoga du soir"])

            let jusqua = try await lister(app, token: compte.token, chemin: "activites?fin=2026-12-02T12:00:00Z")
            XCTAssertEqual(jusqua.map(\.nom), ["Yoga du soir", "Course"])

            let unJour = try await lister(
                app, token: compte.token,
                chemin: "activites?debut=2026-12-02T12:00:00Z&fin=2026-12-02T12:00:00Z"
            )
            XCTAssertEqual(unJour.map(\.nom), ["Yoga du soir"])
        }
    }

    func testListActivitiesSortsByDurationAndDate() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerTroisActivites(app, token: compte.token)

            let dureeCroissante = try await lister(app, token: compte.token, chemin: "activites?tri=duree&ordre=asc")
            XCTAssertEqual(dureeCroissante.map(\.nom), ["Balade", "Course", "Yoga du soir"])

            let dureeDecroissante = try await lister(app, token: compte.token, chemin: "activites?tri=duree")
            XCTAssertEqual(dureeDecroissante.map(\.nom), ["Yoga du soir", "Course", "Balade"])

            let dateCroissante = try await lister(app, token: compte.token, chemin: "activites?ordre=asc")
            XCTAssertEqual(dateCroissante.map(\.nom), ["Course", "Yoga du soir", "Balade"])
        }
    }

    func testListActivitiesCombinesFilters() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await creerTroisActivites(app, token: compte.token)

            let activites = try await lister(
                app, token: compte.token,
                chemin: "activites?dureeMin=20&debut=2026-12-02T12:00:00Z"
            )
            XCTAssertEqual(activites.map(\.nom), ["Yoga du soir"])
        }
    }

    func testShowActivityReturnsActivity() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let activite = try await creerActivite(app, token: compte.token, nom: "Course")

            try await envoyer(app, .GET, "activites/\(activite.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(try res.content.decode(ActiviteResponseDTO.self).id, activite.id)
            }
        }
    }

    func testShowUnknownActivityReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "activites/\(UUID())", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testShowActivityWithMalformedIDReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "activites/pas-un-uuid", token: compte.token) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testShowActivityOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let activiteAlex = try await creerActivite(app, token: alex.token)

            try await envoyer(app, .GET, "activites/\(activiteAlex.id)", token: camille.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testUpdateActivityChangesOnlySentFields() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let activite = try await creerActivite(
                app, token: compte.token, type: "CARDIO", nom: "Course", dureeMinutes: 30, caloriesBrulees: 300
            )

            try await envoyer(
                app, .PUT, "activites/\(activite.id)", token: compte.token,
                body: ActiviteBody(dureeMinutes: 45)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let misAJour = try res.content.decode(ActiviteResponseDTO.self)
                XCTAssertEqual(misAJour.dureeMinutes, 45)
                XCTAssertEqual(misAJour.nom, "Course")
                XCTAssertEqual(misAJour.type, "CARDIO")
                XCTAssertEqual(misAJour.caloriesBrulees, 300)
            }
        }
    }

    func testUpdateActivityChangesTypeNameAndDate() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let activite = try await creerActivite(app, token: compte.token)

            try await envoyer(
                app, .PUT, "activites/\(activite.id)", token: compte.token,
                body: ActiviteBody(type: "yoga", nom: "Yoga", caloriesBrulees: 80, date: dateISO("2026-12-05T10:00:00Z"))
            ) { res in
                let misAJour = try res.content.decode(ActiviteResponseDTO.self)
                XCTAssertEqual(misAJour.type, "YOGA")
                XCTAssertEqual(misAJour.nom, "Yoga")
                XCTAssertEqual(misAJour.caloriesBrulees, 80)
                XCTAssertEqual(misAJour.date, dateISO("2026-12-05T10:00:00Z"))
            }
        }
    }

    func testUpdateActivityWithInvalidValuesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let activite = try await creerActivite(app, token: compte.token)
            let corpsInvalides: [ActiviteBody] = [
                ActiviteBody(dureeMinutes: 0),
                ActiviteBody(nom: ""),
                ActiviteBody(caloriesBrulees: -1),
                ActiviteBody(type: "NATATION"),
            ]
            for corps in corpsInvalides {
                try await envoyer(app, .PUT, "activites/\(activite.id)", token: compte.token, body: corps) { res in
                    XCTAssertEqual(res.status, .badRequest)
                }
            }
        }
    }

    func testUpdateUnknownActivityReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PUT, "activites/\(UUID())", token: compte.token, body: ActiviteBody(dureeMinutes: 45)
            ) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testUpdateActivityOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let activiteAlex = try await creerActivite(app, token: alex.token, dureeMinutes: 30)

            try await envoyer(
                app, .PUT, "activites/\(activiteAlex.id)", token: camille.token, body: ActiviteBody(dureeMinutes: 99)
            ) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            try await envoyer(app, .GET, "activites/\(activiteAlex.id)", token: alex.token) { res in
                XCTAssertEqual(try res.content.decode(ActiviteResponseDTO.self).dureeMinutes, 30)
            }
        }
    }

    func testDeleteActivityReturnsNoContent() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let activite = try await creerActivite(app, token: compte.token)

            try await envoyer(app, .DELETE, "activites/\(activite.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .noContent)
            }
            try await envoyer(app, .GET, "activites/\(activite.id)", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteUnknownActivityReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .DELETE, "activites/\(UUID())", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testDeleteActivityOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let activiteAlex = try await creerActivite(app, token: alex.token)

            try await envoyer(app, .DELETE, "activites/\(activiteAlex.id)", token: camille.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            let activites = try await lister(app, token: alex.token)
            XCTAssertEqual(activites.count, 1)
        }
    }
}
