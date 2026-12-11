@testable import ZakFitAPI
import Fluent
import XCTVapor

final class ProfilTests: XCTestCase {

    private func preferences(_ app: Application, token: String) async throws -> [PreferenceResponseDTO] {
        var liste: [PreferenceResponseDTO] = []
        try await envoyer(app, .GET, "preferences", token: token) { res in
            liste = try res.content.decode([PreferenceResponseDTO].self)
        }
        return liste
    }

    func testShowProfileReturnsCurrentUser() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "profil", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                let profil = try res.content.decode(UtilisateurResponseDTO.self)
                XCTAssertEqual(profil.id, compte.utilisateur.id)
                XCTAssertEqual(profil.email, "camille@example.com")
                XCTAssertNil(profil.taille)
                XCTAssertTrue(profil.preferences.isEmpty)
            }
        }
    }

    func testUpdateProfileChangesOnlySentFields() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PUT, "profil", token: compte.token,
                body: ProfilBody(prenom: "Camila", taille: 170, poids: 62.5, sexe: "FEMME", niveauActivite: "MODERE", objectifSante: "MAINTIEN")
            ) { res in
                XCTAssertEqual(res.status, .ok)
                let profil = try res.content.decode(UtilisateurResponseDTO.self)
                XCTAssertEqual(profil.prenom, "Camila")
                XCTAssertEqual(profil.nom, "Durand")
                XCTAssertEqual(profil.taille, 170)
                XCTAssertEqual(profil.poids, 62.5)
                XCTAssertEqual(profil.sexe, .femme)
                XCTAssertEqual(profil.niveauActivite, .modere)
                XCTAssertEqual(profil.objectifSante, .maintien)
            }

             try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(poids: 61)) { res in
                let profil = try res.content.decode(UtilisateurResponseDTO.self)
                XCTAssertEqual(profil.poids, 61)
                XCTAssertEqual(profil.taille, 170)
                XCTAssertEqual(profil.prenom, "Camila")
            }
        }
    }

    func testUpdateProfileChangesBirthDate() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let naissance = dateISO("1990-05-17T00:00:00Z")

            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(dateNaissance: naissance)) { res in
                XCTAssertEqual(res.status, .ok)
                let enregistree = try XCTUnwrap(try res.content.decode(UtilisateurResponseDTO.self).dateNaissance)
                XCTAssertEqual(enregistree.timeIntervalSince(naissance), 0, accuracy: 86_400)
            }
        }
    }

    func testUpdateProfileLowercasesEmail() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(email: "Nouveau@Example.com")) { res in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(try res.content.decode(UtilisateurResponseDTO.self).email, "nouveau@example.com")
            }
        }
    }

    func testUpdateProfileWithOwnEmailIsAccepted() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(email: "camille@example.com")) { res in
                XCTAssertEqual(res.status, .ok)
            }
        }
    }

    func testUpdateProfileWithEmailOfAnotherUserReturnsConflict() async throws {
        try await withApp { app in
            try await inscrire(app, email: "alex@example.com")
            let compte = try await inscrire(app, email: "camille@example.com")

            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(email: "alex@example.com")) { res in
                XCTAssertEqual(res.status, .conflict)
            }
        }
    }

    func testUpdateProfileWithInvalidValuesReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let corpsInvalides: [ProfilBody] = [
                ProfilBody(taille: 99),
                ProfilBody(taille: 251),
                ProfilBody(poids: 29),
                ProfilBody(poids: 301),
                ProfilBody(prenom: ""),
                ProfilBody(nom: ""),
                ProfilBody(email: "pas-un-email"),
                ProfilBody(sexe: "AUTRE"),
                ProfilBody(niveauActivite: "INTENSE"),
                ProfilBody(objectifSante: "SECHE"),
            ]
            for corps in corpsInvalides {
                try await envoyer(app, .PUT, "profil", token: compte.token, body: corps) { res in
                    XCTAssertEqual(res.status, .badRequest)
                }
            }
        }
    }

    func testUpdateProfileReplacesFoodPreferences() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let catalogue = try await preferences(app, token: compte.token)
            let deux = Array(catalogue.prefix(2)).map(\.id)
            let une = Array(catalogue.prefix(1)).map(\.id)

            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(preferenceIDs: deux)) { res in
                XCTAssertEqual(try res.content.decode(UtilisateurResponseDTO.self).preferences.count, 2)
            }
            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(preferenceIDs: une)) { res in
                let profil = try res.content.decode(UtilisateurResponseDTO.self)
                XCTAssertEqual(profil.preferences.map(\.id), une)
            }
            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(prenom: "Camila")) { res in
                XCTAssertEqual(try res.content.decode(UtilisateurResponseDTO.self).preferences.count, 1)
            }
            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(preferenceIDs: [])) { res in
                XCTAssertTrue(try res.content.decode(UtilisateurResponseDTO.self).preferences.isEmpty)
            }
        }
    }

    func testUpdateProfileWithUnknownPreferenceReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .PUT, "profil", token: compte.token, body: ProfilBody(preferenceIDs: [UUID()])) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(try raison(res), "Une des préférences alimentaires n'existe pas.")
            }
        }
    }
    
    func testChangePasswordReturnsNoContentAndReplacesPassword() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let nouveau = "NouveauMdp2026!"

            try await envoyer(
                app, .PATCH, "profil/mot-de-passe", token: compte.token,
                body: UpdatePasswordDTO(motDePasseActuel: motDePasseValide, nouveauMotDePasse: nouveau)
            ) { res in
                XCTAssertEqual(res.status, .noContent)
            }
            try await envoyer(
                app, .POST, "auth/connexion", body: LoginRequest(email: "camille@example.com", motDePasse: nouveau)
            ) { res in
                XCTAssertEqual(res.status, .ok)
            }
            try await envoyer(
                app, .POST, "auth/connexion", body: LoginRequest(email: "camille@example.com", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .unauthorized)
            }
        }
    }

    func testChangePasswordWithWrongCurrentPasswordReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PATCH, "profil/mot-de-passe", token: compte.token,
                body: UpdatePasswordDTO(motDePasseActuel: "Incorrect2026!", nouveauMotDePasse: "NouveauMdp2026!")
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(try raison(res), "Le mot de passe actuel est incorrect.")
            }
        }
    }

    func testChangePasswordWithSamePasswordReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(
                app, .PATCH, "profil/mot-de-passe", token: compte.token,
                body: UpdatePasswordDTO(motDePasseActuel: motDePasseValide, nouveauMotDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .badRequest)
                XCTAssertEqual(try raison(res), "Le nouveau mot de passe doit être différent de l'ancien.")
            }
        }
    }

    func testChangePasswordWithWeakNewPasswordReturnsBadRequest() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            for faible in ["Court1!", "sansmajuscule1!", "SansChiffre!!", "SansSpecial2026"] {
                try await envoyer(
                    app, .PATCH, "profil/mot-de-passe", token: compte.token,
                    body: UpdatePasswordDTO(motDePasseActuel: motDePasseValide, nouveauMotDePasse: faible)
                ) { res in
                    XCTAssertEqual(res.status, .badRequest, "« \(faible) » doit être refusé")
                }
            }
        }
    }

    func testDeleteProfileReturnsNoContentAndRemovesAccount() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .DELETE, "profil", token: compte.token) { res in
                XCTAssertEqual(res.status, .noContent)
            }
            try await envoyer(
                app, .POST, "auth/connexion", body: LoginRequest(email: "camille@example.com", motDePasse: motDePasseValide)
            ) { res in
                XCTAssertEqual(res.status, .unauthorized)
            }
        }
    }

    func testDeleteProfileAlsoDeletesUserData() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)
            let poulet = try await alimentCommun(app, token: compte.token, recherche: "Poulet")
            try await creerRepas(app, token: compte.token, lignes: [(poulet, 200)])
            try await creerActivite(app, token: compte.token)
            try await creerAlimentPerso(app, token: compte.token)

            try await envoyer(app, .DELETE, "profil", token: compte.token) { _ in }

            let repas = try await Repas.query(on: app.db).count()
            let lignes = try await LigneRepas.query(on: app.db).count()
            let activites = try await Activite.query(on: app.db).count()
            XCTAssertEqual(repas, 0)
            XCTAssertEqual(lignes, 0)
            XCTAssertEqual(activites, 0)
            let communs = try await Aliment.query(on: app.db).filter(\.$estPersonnalise == false).count()
            XCTAssertGreaterThan(communs, 0)
        }
    }

    func testDeleteProfileKeepsOtherUsersData() async throws {
        try await withApp { app in
            let camille = try await inscrire(app, email: "camille@example.com")
            let alex = try await inscrire(app, email: "alex@example.com")
            try await creerActivite(app, token: alex.token)

            try await envoyer(app, .DELETE, "profil", token: camille.token) { _ in }

            try await envoyer(app, .GET, "activites", token: alex.token) { res in
                XCTAssertEqual(try res.content.decode([ActiviteResponseDTO].self).count, 1)
            }
        }
    }
}
