import Foundation

protocol NotificationServiceProtocol {
    func recuperer() async throws -> [AppNotification]

    func marquerCommeLue(_ notification: AppNotification) async throws -> AppNotification
}
