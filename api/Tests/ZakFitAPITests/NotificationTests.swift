@testable import ZakFitAPI
import XCTVapor

final class NotificationTests: XCTestCase {

    private func lister(_ app: Application, token: String) async throws -> [NotificationResponseDTO] {
        var notifications: [NotificationResponseDTO] = []
        try await envoyer(app, .GET, "notifications", token: token) { res in
            XCTAssertEqual(res.status, .ok)
            notifications = try res.content.decode([NotificationResponseDTO].self)
        }
        return notifications
    }

    func testListNotificationsReturnsWelcomeMessageOfNewUser() async throws {
        try await withApp { app in
            let compte = try await inscrire(app, prenom: "Camille")

            let notifications = try await lister(app, token: compte.token)
            XCTAssertEqual(notifications.count, 1)
            XCTAssertEqual(notifications.first?.type, .messageMotivant)
            XCTAssertEqual(notifications.first?.estLue, false)
            XCTAssertTrue(notifications.first?.message.contains("Camille") ?? false)
        }
    }

    func testListNotificationsReturnsOnlyOwnNotifications() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            try await creerActivite(app, token: alex.token)

            let deCamille = try await lister(app, token: camille.token)
            let dAlex = try await lister(app, token: alex.token)
            XCTAssertEqual(deCamille.count, 1)
            XCTAssertEqual(dAlex.count, 2)
        }
    }

    func testMarkNotificationAsReadReturnsUpdatedNotification() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let listenotification = try await lister(app, token: compte.token)
            let notification = try XCTUnwrap(listenotification.first)

            try await envoyer(
                app, .PATCH, "notifications/\(notification.id)", token: compte.token,
                body: UpdateNotificationDTO(estLue: true)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertTrue(try res.content.decode(NotificationResponseDTO.self).estLue)
            }
            let apres = try await lister(app, token: compte.token)
            XCTAssertEqual(apres.first?.estLue, true)
        }
    }

    func testMarkNotificationAsUnreadIsAccepted() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let listenotification = try await lister(app, token: compte.token)
            let notification = try XCTUnwrap(listenotification.first)
            try await envoyer(
                app, .PATCH, "notifications/\(notification.id)", token: compte.token,
                body: UpdateNotificationDTO(estLue: true)
            ) { _ in }

            try await envoyer(
                app, .PATCH, "notifications/\(notification.id)", token: compte.token,
                body: UpdateNotificationDTO(estLue: false)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertFalse(try res.content.decode(NotificationResponseDTO.self).estLue)
            }
        }
    }

    func testMarkNotificationWithInvalidBodyReturnsClientError() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let listenotification = try await lister(app, token: compte.token)
            let notification = try XCTUnwrap(listenotification.first)
            struct CorpsInvalide: Content { var estLue: String }

            try await envoyer(
                app, .PATCH, "notifications/\(notification.id)", token: compte.token,
                body: CorpsInvalide(estLue: "oui")
            ) { res in
                XCTAssertTrue((400...499).contains(res.status.code))
            }
        }
    }

    func testMarkUnknownNotificationReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PATCH, "notifications/\(UUID())", token: compte.token, body: UpdateNotificationDTO(estLue: true)
            ) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }

    func testMarkNotificationWithMalformedIDReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PATCH, "notifications/pas-un-uuid", token: compte.token, body: UpdateNotificationDTO(estLue: true)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testMarkNotificationOfAnotherUserReturnsNotFound() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            let listenotificationAlex = try await lister(app, token: alex.token)
            let notificationAlex = try XCTUnwrap(listenotificationAlex.first)

            try await envoyer(
                app, .PATCH, "notifications/\(notificationAlex.id)", token: camille.token,
                body: UpdateNotificationDTO(estLue: true)
            ) { res in
                XCTAssertEqual(res.status, .notFound)
            }
            let apres = try await lister(app, token: alex.token)
            XCTAssertEqual(apres.first?.estLue, false)
        }
    }
}
