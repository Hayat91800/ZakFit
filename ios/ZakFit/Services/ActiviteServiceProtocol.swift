import Foundation

protocol ActiviteServiceProtocol {
    func recuperer(depuis debut: Date) async throws -> [Activite]
    func ajouter(_ activite: Activite) async throws -> Activite
    func supprimer(_ activite: Activite) async throws

    func modifier(_ activite: Activite) async throws -> Activite
}
