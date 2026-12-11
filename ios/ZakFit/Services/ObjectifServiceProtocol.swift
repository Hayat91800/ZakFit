import Foundation

protocol ObjectifServiceProtocol {
    func recupererObjectifs() async throws -> [Objectif]
    func enregistrer(_ objectif: Objectif) async throws -> Objectif
}
