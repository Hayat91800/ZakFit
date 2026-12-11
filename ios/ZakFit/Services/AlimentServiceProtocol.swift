import Foundation

protocol AlimentServiceProtocol {
    func rechercher(_ texte: String) async throws -> [Aliment]
    func creer(nom: String, calories100g: Double, proteines100g: Double,
               glucides100g: Double, lipides100g: Double) async throws -> Aliment
}
