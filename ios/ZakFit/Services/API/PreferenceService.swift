import Foundation

struct PreferenceService: PreferenceServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recuperer() async throws -> [PreferenceAlimentaire] {
        try await api.requete("GET", "/preferences")
    }
}
