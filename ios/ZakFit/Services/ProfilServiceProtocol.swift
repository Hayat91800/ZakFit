import Foundation

protocol ProfilServiceProtocol {
    func recuperer() async throws -> Utilisateur
    func mettreAJour(_ utilisateur: Utilisateur) async throws -> Utilisateur

    func changerMotDePasse(actuel: String, nouveau: String) async throws
}
