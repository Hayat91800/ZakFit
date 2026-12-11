import Foundation

@Observable
final class ActiviteFormulaireViewModel {
    var type: TypeActivite
    var nom: String
    var duree: String
    var calories: String
    var date: Date

    var erreurNom: String?
    var erreurDuree: String?
    var erreurCalories: String?
    var messageErreur: String?
    var enCours = false

    let activiteExistante: Activite?

    init(activite: Activite? = nil) {
        activiteExistante = activite
        type = activite?.type ?? .cardio
        nom = activite?.nom ?? ""
        duree = activite.map { String($0.dureeMinutes) } ?? ""
        calories = activite?.caloriesBrulees.map { String($0) } ?? ""
        date = activite?.date ?? .now
    }

    var estModification: Bool { activiteExistante != nil }
    var boutonActif: Bool { !nom.isEmpty && !duree.isEmpty && !enCours }

    func enregistrer(journal: JournalStore) async -> Bool {
        messageErreur = nil
        erreurNom = nom.trimmingCharacters(in: .whitespaces).isEmpty ? "Saisissez le nom de l’activité." : nil
        let minutesSaisies = Int(duree)
        erreurDuree = (1...1440).contains(minutesSaisies ?? 0) ? nil : "Saisissez une durée entre 1 et 1 440 min."
        let kcal: Int? = calories.isEmpty ? nil : Int(calories)
        erreurCalories = calories.isEmpty || (kcal ?? -1) >= 0 ? nil : "Saisissez un nombre positif."
        guard erreurNom == nil, erreurDuree == nil, erreurCalories == nil, let minutes = minutesSaisies else { return false }

        enCours = true
        defer { enCours = false }
        let activite = Activite(
            id: activiteExistante?.id ?? UUID(),
            type: type,
            nom: nom.trimmingCharacters(in: .whitespaces),
            dureeMinutes: minutes,
            caloriesBrulees: kcal,
            date: date
        )
        do {
            if estModification {
                try await journal.modifier(activite)
            } else {
                try await journal.ajouter(activite)
            }
            return true
        } catch {
            messageErreur = error.localizedDescription
            return false
        }
    }

    func supprimer(journal: JournalStore) async -> Bool {
        guard let activiteExistante else { return false }
        enCours = true
        defer { enCours = false }
        do {
            try await journal.supprimer(activiteExistante)
            return true
        } catch {
            messageErreur = error.localizedDescription
            return false
        }
    }
}
