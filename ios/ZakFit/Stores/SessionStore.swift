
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

    func restaurer() async {
        guard utilisateur == nil, TokenStore.lire() != nil else { return }
        do {
            let profil = try await profilService.recuperer()
            let objectifs = try await objectifService.recupererObjectifs()
            ouvrirSession(profil, onboardingTermine: !objectifs.isEmpty)
        } catch {
        }
    }

    func ouvrirSession(_ utilisateur: Utilisateur, onboardingTermine: Bool = true) {
        self.utilisateur = utilisateur
        self.onboardingTermine = onboardingTermine
    }

    func fermerSession() {
        TokenStore.supprimer()
        utilisateur = nil
        onboardingTermine = false
    }

    func mettreAJour(_ modifie: Utilisateur) async throws {
        utilisateur = try await profilService.mettreAJour(modifie)
    }

    func changerMotDePasse(actuel: String, nouveau: String) async throws {
        try await profilService.changerMotDePasse(actuel: actuel, nouveau: nouveau)
    }
}
