//
//  SessionStore.swift
//  ZakFit
//
//  Created by apprenant144 on 28/11/2026.
//

import SwiftUI

@Observable
final class SessionStore {
    var utilisateur: Utilisateur?
    var onboardingTermine = false

    var estConnecte: Bool { utilisateur != nil }

    @ObservationIgnored private let profilService: any ProfilServiceProtocol
    @ObservationIgnored private let objectifService: any ObjectifServiceProtocol

    init(profilService: any ProfilServiceProtocol = ProfilService(),
         objectifService: any ObjectifServiceProtocol = ObjectifService()) {
        self.profilService = profilService
        self.objectifService = objectifService
    }

    // Au lancement : si un token est rangé dans le Keychain, on recharge le profil
    // au lieu de redemander la connexion.
    func restaurer() async {
        guard utilisateur == nil, TokenStore.lire() != nil else { return }
        do {
            let profil = try await profilService.recuperer()
            let objectifs = try await objectifService.recupererObjectifs()
            // Sans objectif enregistré, l'onboarding n'a pas été terminé.
            ouvrirSession(profil, onboardingTermine: !objectifs.isEmpty)
        } catch {
            // Token expiré ou API arrêtée : on reste sur l'écran de connexion.
        }
    }

    // onboardingTermine vaut `true` pour une connexion (profil déjà rempli) et `false` après une inscription.
    func ouvrirSession(_ utilisateur: Utilisateur, onboardingTermine: Bool = true) {
        self.utilisateur = utilisateur
        self.onboardingTermine = onboardingTermine
    }

    func fermerSession() {
        TokenStore.supprimer()
        utilisateur = nil
        onboardingTermine = false
    }

    // Enregistre les modifications du profil et met à jour l'utilisateur connecté.
    func mettreAJour(_ modifie: Utilisateur) async throws {
        utilisateur = try await profilService.mettreAJour(modifie)
    }

    func changerMotDePasse(actuel: String, nouveau: String) async throws {
        try await profilService.changerMotDePasse(actuel: actuel, nouveau: nouveau)
    }
}
