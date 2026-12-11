import Foundation

struct NotificationService: NotificationServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func recuperer() async throws -> [AppNotification] {
        try await api.requete("GET", "/notifications")
    }

    func marquerCommeLue(_ notification: AppNotification) async throws -> AppNotification {
        try await api.requete("PATCH", "/notifications/\(notification.id.uuidString)", corps: NotificationLuePayload(estLue: true))
    }
}
