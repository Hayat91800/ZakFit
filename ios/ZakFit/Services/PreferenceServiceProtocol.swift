import Foundation

protocol PreferenceServiceProtocol {
    func recuperer() async throws -> [PreferenceAlimentaire]
}
