import Foundation

struct AlimentPayload: Encodable {
    let nom: String
    let calories100g: Double
    let proteines100g: Double
    let glucides100g: Double
    let lipides100g: Double
}

struct NotificationLuePayload: Encodable {
    let estLue: Bool
}

struct MotDePassePayload: Encodable {
    let motDePasseActuel: String
    let nouveauMotDePasse: String
}

struct RappelPayload: Encodable {
    let estActif: Bool
    let heureRappel: String?

    init(_ rappel: RappelParametre) {
        estActif = rappel.estActif
        heureRappel = rappel.type == .poids ? rappel.heureRappel : nil
    }
}

struct RappelReponse: Decodable {
    let id: UUID
    let type: TypeRappel
    let heureRappel: String?
    let estActif: Bool

    func versRappel() -> RappelParametre {
        RappelParametre(id: id, type: type, heureRappel: heureRappel ?? "08:00", estActif: estActif)
    }
}
