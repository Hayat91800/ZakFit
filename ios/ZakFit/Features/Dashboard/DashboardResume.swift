import Foundation

struct JourCalories: Identifiable {
    let date: Date
    let calories: Double
    var id: Date { date }
}

// Tout ce que le tableau de bord affiche, calculé à partir du journal et de l'objectif.
// Ce n'est qu'une photo à un instant donné : la vue la recalcule à chaque changement des stores.
struct DashboardResume {
    let objectif: Int
    let caloriesConsommees: Int
    let proteines: Int
    let glucides: Int
    let lipides: Int
    let caloriesBrulees: Int
    let minutesActivite: Int
    let semaine: [JourCalories]

    init(journal: JournalStore, objectif: Int, date: Date = .now) {
        self.objectif = objectif
        caloriesConsommees = Int(journal.calories(le: date).rounded())
        proteines = Int(journal.proteines(le: date).rounded())
        glucides = Int(journal.glucides(le: date).rounded())
        lipides = Int(journal.lipides(le: date).rounded())
        caloriesBrulees = journal.caloriesBrulees(le: date)
        minutesActivite = journal.minutesActivite(le: date)

        // Semaine du lundi au dimanche
        var calendrier = Calendar(identifier: .gregorian)
        calendrier.firstWeekday = 2
        let debut = calendrier.dateInterval(of: .weekOfYear, for: date)?.start ?? date
        semaine = (0..<7)
            .compactMap { calendrier.date(byAdding: .day, value: $0, to: debut) }
            .map { JourCalories(date: $0, calories: journal.calories(le: $0)) }
    }

    var restantes: Int { objectif - caloriesConsommees }
    var estDepasse: Bool { caloriesConsommees > objectif }
    var progression: Double { objectif > 0 ? Double(caloriesConsommees) / Double(objectif) : 0 }

    var texteObjectif: String {
        if caloriesConsommees == 0 {
            return "Objectif \(objectif.enMilliers) kcal · \(objectif.enMilliers) kcal à consommer"
        } else if estDepasse {
            return "Objectif \(objectif.enMilliers) kcal · dépassé de \((-restantes).enMilliers) kcal"
        } else {
            return "Objectif \(objectif.enMilliers) kcal · il vous reste \(restantes.enMilliers) kcal"
        }
    }

    var titreBadge: String { estDepasse ? "Objectif dépassé" : "Dans l’objectif" }
    var varianteBadge: AppBadge.Variante { estDepasse ? .warning : .success }
}
