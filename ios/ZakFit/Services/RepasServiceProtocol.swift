import Foundation

protocol RepasServiceProtocol {
    func recuperer(depuis debut: Date) async throws -> [Repas]
    func ajouter(_ repas: Repas) async throws -> Repas
    func supprimer(_ repas: Repas) async throws
}
