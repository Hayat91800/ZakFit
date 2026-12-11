@testable import ZakFitAPI
import JWT
import XCTVapor

final class SecurityTests: XCTestCase {

    private func jeton(pour id: UUID, expiration: Date, secret: String = secretDeTest) throws -> String {
        var payload = UtilisateurPayload(id: id)
        payload.expiration = expiration
        return try JWTSigner.hs256(key: secret).sign(payload)
    }

    func testPublicRootReturnsOk() async throws {
        try await withApp { app in
            try await envoyer(app, .GET, "/") { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(res.body.string, "It works!")
            }
        }
    }

    func testProtectedRoutesWithoutTokenReturnUnauthorized() async throws {
        try await withApp { app in
            let id = UUID()
            let routes: [(HTTPMethod, String)] = [
                (.GET, "profil"), (.PUT, "profil"), (.PATCH, "profil/mot-de-passe"), (.DELETE, "profil"),
                (.GET, "preferences"), (.GET, "types-activite"),
                (.GET, "objectifs"), (.GET, "objectifs/courant"), (.POST, "objectifs"),
                (.GET, "aliments"), (.POST, "aliments"), (.DELETE, "aliments/\(id)"),
                (.GET, "repas"), (.POST, "repas"), (.GET, "repas/\(id)"), (.DELETE, "repas/\(id)"),
                (.DELETE, "repas/\(id)/lignes/\(id)"),
                (.GET, "activites"), (.POST, "activites"), (.GET, "activites/\(id)"),
                (.PUT, "activites/\(id)"), (.DELETE, "activites/\(id)"),
                (.GET, "notifications"), (.PATCH, "notifications/\(id)"),
                (.GET, "rappels"), (.PUT, "rappels/\(id)"),
            ]
            for (methode, chemin) in routes {
                try await envoyer(app, methode, chemin) { res in
                    XCTAssertEqual(res.status, .unauthorized, "\(methode) /\(chemin) doit exiger un jeton")
                }
            }
        }
    }

    func testMalformedTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await envoyer(app, .GET, "profil", token: "ceci-n-est-pas-un-jeton") { res in
                XCTAssertEqual(res.status, .unauthorized)
                XCTAssertEqual(try raison(res), "Token manquant ou invalide.")
            }
        }
    }

    func testExpiredTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let expire = try jeton(pour: compte.utilisateur.id, expiration: Date().addingTimeInterval(-60))

            try await envoyer(app, .GET, "profil", token: expire) { res in
                XCTAssertEqual(res.status, .unauthorized)
            }
        }
    }

    func testTokenSignedWithAnotherSecretReturnsUnauthorized() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let falsifie = try jeton(
                pour: compte.utilisateur.id,
                expiration: Date().addingTimeInterval(3600),
                secret: "une-autre-cle"
            )

            try await envoyer(app, .GET, "profil", token: falsifie) { res in
                XCTAssertEqual(res.status, .unauthorized)
            }
        }
    }

    func testValidTokenOfDeletedUserReturnsNotFound() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            try await envoyer(app, .DELETE, "profil", token: compte.token) { _ in }

            // Le jeton est encore valide mais le compte n'existe plus.
            try await envoyer(app, .GET, "profil", token: compte.token) { res in
                XCTAssertEqual(res.status, .notFound)
            }
        }
    }
}
