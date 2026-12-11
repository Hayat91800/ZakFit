import SwiftUI

// Notifications de l'utilisateur + bannière affichée en haut de l'écran quand une arrive.
@Observable
final class NotificationStore {
    var notifications: [AppNotification] = []
    var banniere: AppNotification?

    var nombreNonLues: Int { notifications.filter { !$0.estLue }.count }

    @ObservationIgnored private let service: any NotificationServiceProtocol

    init(service: any NotificationServiceProtocol = NotificationService()) {
        self.service = service
    }

    func charger() async {
        guard notifications.isEmpty else { return }
        notifications = (try? await service.recuperer()) ?? []

        // Simule l'arrivée d'une notification : la première non lue s'affiche en bannière.
        if let premiere = notifications.first(where: { !$0.estLue }) {
            Task { await afficherBanniere(premiere) }
        }
    }

    func afficherBanniere(_ notification: AppNotification) async {
        banniere = notification
        try? await Task.sleep(for: .seconds(5))
        if banniere?.id == notification.id { banniere = nil }
    }

    func masquerBanniere() {
        banniere = nil
    }

    //Marque une notification comme lue 
    func marquerCommeLue(_ notification: AppNotification) async {
        guard let index = notifications.firstIndex(where: { $0.id == notification.id }),
              !notifications[index].estLue else { return }
        notifications[index].estLue = true
        do {
            _ = try await service.marquerCommeLue(notification)
        } catch {
            if let retour = notifications.firstIndex(where: { $0.id == notification.id }) {
                notifications[retour].estLue = false
            }
        }
    }

    func toutMarquerCommeLu() async {
        for notification in notifications where !notification.estLue {
            await marquerCommeLue(notification)
        }
    }

    func reinitialiser() {
        notifications = []
        banniere = nil
    }
}
