
import Foundation

protocol AuthServiceProtocol {
    func connexion(email: String, motDePasse: String) async throws -> Utilisateur
    func inscription(prenom: String, nom: String, email: String, motDePasse: String) async throws -> Utilisateur
}
