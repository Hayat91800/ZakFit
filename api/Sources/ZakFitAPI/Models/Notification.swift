import Fluent
import Vapor

final class Notification: Model, @unchecked Sendable {
    static let schema = "notification"

    @ID(custom: "id_notification", generatedBy: .random) var id: UUID?
    @Parent(key: "id_utilisateur") var utilisateur: Utilisateur
    @Field(key: "type_notification") var type: TypeNotification
    @Field(key: "message_notification") var message: String
    @Field(key: "date_envoi_notification") var dateEnvoi: Date
    @Field(key: "est_lue") var estLue: Bool

    init() {
        self.estLue = false
    }

    // Crée une notification prête à être enregistrée (non lue, envoyée maintenant)
    init(utilisateurID: UUID, type: TypeNotification, message: String) {
        self.$utilisateur.id = utilisateurID
        self.type = type
        self.message = message
        self.dateEnvoi = Date()
        self.estLue = false
    }
}
