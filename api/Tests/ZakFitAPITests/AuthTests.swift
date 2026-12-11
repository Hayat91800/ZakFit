@testable import ZakFitAPI
import XCTVapor

final class AuthTests: XCTestCase {

    func testSignUpReturnsTokenAndUser() async throws {
        try await withApp { app in
            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(
                    prenom: "Camille", nom: "Durand", email: "camille@example.com", motDePasse: motDePasseValide
                )
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let reponse = try res.content.decode(AuthResponseDTO.self)
                XCTAssertFalse(reponse.token.isEmpty)
                XCTAssertEqual(reponse.utilisateur.prenom, "Camille")
                XCTAssertEqual(reponse.utilisateur.nom, "Durand")
                XCTAssertEqual(reponse.utilisateur.email, "camille@example.com")
                XCTAssertTrue(reponse.utilisateur.preferences.isEmpty)
            }
        }
    }

    // La validation .email de Vapor s'applique au JSON brut et refuse cet email (domaine en majuscules) :
    // l'inscription est donc rejetée avant le passage en minuscules.
    func testSignUpWithUppercaseEmailReturnsBadRequest() async throws {
        try await withApp { app in
            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(prenom: "Camille", nom: "Durand", email: "Camille@Example.COM", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testSignUpCreatesFourDisabledRemindersAndWelcomeNotification() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "rappels", token: compte.token) { res in
                let rappels = try res.content.decode([RappelResponseDTO].self)
                XCTAssertEqual(rappels.count, 4)
                XCTAssertEqual(Set(rappels.map(\.type)), Set(TypeRappel.allCases))
                XCTAssertTrue(rappels.allSatisfy { !$0.estActif })
            }
            try await envoyer(app, .GET, "notifications", token: compte.token) { res in
                let notifications = try res.content.decode([NotificationResponseDTO].self)
                XCTAssertEqual(notifications.count, 1)
                XCTAssertEqual(notifications.first?.type, .messageMotivant)
                XCTAssertEqual(notifications.first?.estLue, false)
            }
        }
    }

    func testSignUpWithTakenEmailReturnsConflict() async throws {
        try await withApp { app in
            try await inscrire(app)

            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(
                    prenom: "Alex", nom: "Martin", email: "camille@example.com", motDePasse: motDePasseValide
                )
            ) { res in
                XCTAssertEqual(res.status, .conflict)
                XCTAssertEqual(try raison(res), "Un compte existe déjà avec cet email.")
            }
        }
    }

    func testSignUpWithTakenEmailInDifferentCaseReturnsConflict() async throws {
        try await withApp { app in
            try await inscrire(app, email: "camille@example.com")

            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(
                    prenom: "Alex", nom: "Martin", email: "CAMILLE@example.com", motDePasse: motDePasseValide
                )
            ) { res in
                XCTAssertEqual(res.status, .conflict)
            }
        }
    }

    func testSignUpWithInvalidEmailReturnsBadRequest() async throws {
        try await withApp { app in
            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(prenom: "Camille", nom: "Durand", email: "pas-un-email", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testSignUpWithShortPasswordReturnsBadRequest() async throws {
        try await withApp { app in
            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(prenom: "Camille", nom: "Durand", email: "camille@example.com", motDePasse: "Ab1!")
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testSignUpWithPasswordMissingRulesReturnsBadRequest() async throws {
        try await withApp { app in
            // 8 caractères ou plus, mais ni majuscule, ni chiffre, ni caractère spécial
            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(prenom: "Camille", nom: "Durand", email: "camille@example.com", motDePasse: "motdepasse")
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(
                    try raison(res),
                    "Le mot de passe doit contenir au moins une majuscule, un chiffre et un caractère spécial."
                )
            }
        }
    }

    func testSignUpWithEmptyFirstNameReturnsBadRequest() async throws {
        try await withApp { app in
            try await envoyer(
                app, .POST, "auth/inscription",
                body: InscriptionBody(prenom: "", nom: "Durand", email: "camille@example.com", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testSignUpWithMissingFieldReturnsBadRequest() async throws {
        try await withApp { app in
            struct SansNom: Content {
                var prenom: String
                var email: String
                var motDePasse: String
            }
            try await envoyer(
                app, .POST, "auth/inscription",
                body: SansNom(prenom: "Camille", email: "camille@example.com", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }
    
    func testLoginReturnsTokenAndUser() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .POST, "auth/connexion",
                body: LoginRequest(email: "camille@example.com", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let reponse = try res.content.decode(AuthResponseDTO.self)
                XCTAssertFalse(reponse.token.isEmpty)
                XCTAssertEqual(reponse.utilisateur.id, compte.utilisateur.id)
            }
        }
    }

    func testLoginIgnoresEmailCaseAndSpaces() async throws {
        try await withApp { app in
            try await inscrire(app)

            try await envoyer(
                app, .POST, "auth/connexion",
                body: LoginRequest(email: "  CAMILLE@Example.com ", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .ok)
            }
        }
    }

    func testLoginWithWrongPasswordReturnsUnauthorized() async throws {
        try await withApp { app in
            try await inscrire(app)

            try await envoyer(
                app, .POST, "auth/connexion",
                body: LoginRequest(email: "camille@example.com", motDePasse: "MauvaisMotDePasse1!")
            ) { res in
                XCTAssertEqual(res.status, .unauthorized)
                XCTAssertEqual(try raison(res), "Email ou mot de passe incorrect.")
            }
        }
    }

    func testLoginWithUnknownEmailReturnsSameErrorAsWrongPassword() async throws {
        try await withApp { app in
            // Le message est identique dans les deux cas : on ne révèle pas si le compte existe.
            try await envoyer(
                app, .POST, "auth/connexion",
                body: LoginRequest(email: "inconnu@example.com", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .unauthorized)
                XCTAssertEqual(try raison(res), "Email ou mot de passe incorrect.")
            }
        }
    }

    func testLoginWithMissingPasswordReturnsBadRequest() async throws {
        try await withApp { app in
            struct SansMotDePasse: Content { var email: String }
            try await envoyer(
                app, .POST, "auth/connexion", body: SansMotDePasse(email: "camille@example.com")
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
            }
        }
    }

    func testTokenFromSignUpGivesAccessToProfile() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "profil", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(try res.content.decode(UtilisateurResponseDTO.self).id, compte.utilisateur.id)
            }
        }
    }
}
