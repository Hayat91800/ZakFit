import Vapor

struct UpdateRappelDTO: Content, Validatable {
    let estActif: Bool?
    let heureRappel: String?

    static func validations(_ validations: inout Validations) {
        validations.add("heureRappel", as: String.self, is: .count(5...5), required: false)
    }

    func verifierHeure() throws {
        guard let heureRappel else { return }
        let parties = heureRappel.split(separator: ":")
        guard parties.count == 2,
              let heures = Int(parties[0]),
              let minutes = Int(parties[1]),
              (0...23).contains(heures),
              (0...59).contains(minutes) else {
            throw Abort(.badRequest, reason: "L'heure du rappel doit être au format HH:mm.")
        }
    }
}
