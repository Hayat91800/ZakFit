//
//  ConnexionViewModel.swift
//  ZakFit
//
//  Created by apprenant144 on 28/11/2026.
//

import Foundation

@Observable
final class ConnexionViewModel {
    var email = ""
    var motDePasse = ""

    var enCours = false
    var erreurEmail: String?
    var erreurMotDePasse: String?
    var messageErreur: String?

    private let service: any AuthServiceProtocol

    init(service: any AuthServiceProtocol = AuthService()) {
        self.service = service
    }

    // bouton grisé tant qu'un champ est vide et pendant un chargement
    var boutonActif: Bool {
        !email.isEmpty && !motDePasse.isEmpty && !enCours
    }

    func seConnecter(session: SessionStore) async {
        messageErreur = nil
        erreurEmail = Validator.isEmailValide(email) ? nil : "Email invalide."
        erreurMotDePasse = motDePasse.isEmpty ? "Saisissez votre mot de passe." : nil
        guard erreurEmail == nil, erreurMotDePasse == nil else { return }

        enCours = true
        defer { enCours = false }

        do {
            let utilisateur = try await service.connexion(email: email, motDePasse: motDePasse)
            session.ouvrirSession(utilisateur)
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
