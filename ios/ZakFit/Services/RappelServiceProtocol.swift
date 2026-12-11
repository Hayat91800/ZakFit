import Foundation

protocol RappelServiceProtocol {
    func recuperer() async throws -> [RappelParametre]
    func mettreAJour(_ rappel: RappelParametre) async throws -> RappelParametre
}
