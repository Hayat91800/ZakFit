@testable import ZakFitAPI
import XCTVapor

final class RappelTests: XCTestCase {

    private func lister(_ app: Application, token: String) async throws -> [RappelResponseDTO] {
        var rappels: [RappelResponseDTO] = []
        try await envoyer(app, .GET, "rappels", token: token) { res in
            XCTAssertEqual(res.status, .ok)
            rappels = try res.content.decode([RappelResponseDTO].self)
        }
        return rappels
    }

    private func rappel(_ type: TypeRappel, dans rappels: [RappelResponseDTO]) throws -> RappelResponseDTO {
        try XCTUnwrap(rappels.first { $0.type == type })
    }

    func testListRemindersReturnsFourDisabledReminders() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            let rappels = try await lister(app, token: compte.token)
            XCTAssertEqual(rappels.count, 4)
            XCTAssertEqual(Set(rappels.map(\.type)), Set(TypeRappel.allCases))
            XCTAssertTrue(rappels.allSatisfy { !$0.estActif })
        }
    }

    func testListRemindersReturnsOnlyOwnReminders() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")

            let rappelsCamille = try await lister(app, token: camille.token)
            let rappelsAlex = try await lister(app, token: alex.token)
            XCTAssertTrue(Set(rappelsCamille.map(\.id)).isDisjoint(with: Set(rappelsAlex.map(\.id))))
        }
    }

    func testEnableReminderReturnsUpdatedReminder() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let entrainement = try rappel(.entrainement, dans: try await lister(app, token: compte.token))

            try await envoyer(
                app, .PUT, "rappels/\(entrainement.id)", token: compte.token,
                body: UpdateRappelDTO(estActif: true, heureRappel: nil)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertTrue(try res.content.decode(RappelResponseDTO.self).estActif)
            }
            let apres = try rappel(.entrainement, dans: try await lister(app, token: compte.token))
            XCTAssertTrue(apres.estActif)
        }
    }

    func testUpdateReminderTimeIsSaved() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poids = try rappel(.poids, dans: try await lister(app, token: compte.token))

            try await envoyer(
                app, .PUT, "rappels/\(poids.id)", token: compte.token,
                body: UpdateRappelDTO(estActif: true, heureRappel: "07:30")
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let misAJour = try res.content.decode(RappelResponseDTO.self)
                XCTAssertEqual(misAJour.heureRappel, "07:30")
                XCTAssertTrue(misAJour.estActif)
            }
        }
    }

    func testUpdateReminderWithEmptyBodyChangesNothing() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let avant = try rappel(.poids, dans: try await lister(app, token: compte.token))

            try await envoyer(
                app, .PUT, "rappels/\(avant.id)", token: compte.token,
                body: UpdateRappelDTO(estActif: nil, heureRappel: nil)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let apres = try res.content.decode(RappelResponseDTO.self)
                XCTAssertEqual(apres.estActif, avant.estActif)
                XCTAssertEqual(apres.heureRappel, avant.heureRappel)
            }
        }
    }

    func testUpdateReminderWithInvalidTimeReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poids = try rappel(.poids, dans: try await lister(app, token: compte.token))

            for heure in ["7:30", "25:00", "12:60", "25:99", "ab:cd", "0730h"] {
                try await envoyer(
                    app, .PUT, "rappels/\(poids.id)", token: compte.token,
                    body: UpdateRappelDTO(estActif: nil, heureRappel: heure)
                ) { res in
                    XCTAssertEqual(res.status, .badRequest, "« \(heure) » doit être refusé")
                }
            }
        }
    }

    func testUpdateUnknownReminderReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PUT, "rappels/\(UUID())", token: compte.token,
                body: UpdateRappelDTO(estActif: true, heureRappel: nil)
            ) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testUpdateReminderWithMalformedIDReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PUT, "rappels/pas-un-uuid", token: compte.token,
                body: UpdateRappelDTO(estActif: true, heureRappel: nil)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testUpdateReminderOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let rappelAlex = try rappel(.entrainement, dans: try await lister(app, token: alex.token))

            try await envoyer(
                app, .PUT, "rappels/\(rappelAlex.id)", token: camille.token,
                body: UpdateRappelDTO(estActif: true, heureRappel: nil)
            ) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            let apres = try rappel(.entrainement, dans: try await lister(app, token: alex.token))
            XCTAssertFalse(apres.estActif)
        }
    }
}
