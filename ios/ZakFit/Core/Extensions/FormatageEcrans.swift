import Foundation

extension Double {
    var enDecimale: String {
        formatted(.number.grouping(.never).precision(.fractionLength(0...1)).locale(Locale(identifier: "fr_FR")))
    }
}

extension String {
    var enNombre: Double? {
        Double(trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }
}

extension Date {
    var jourCompletMinuscule: String {
        formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "fr_FR")))
    }

    var titreRelatif: String {
        let calendrier = Calendar.current
        if calendrier.isDateInToday(self) { return "Aujourd’hui" }
        if calendrier.isDateInYesterday(self) { return "Hier" }
        if calendrier.isDateInTomorrow(self) { return "Demain" }
        return jourComplet
    }

    var dateLongue: String {
        formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "fr_FR")))
    }

    var jourMoisCourt: String {
        formatted(.dateTime.day().month(.abbreviated).locale(Locale(identifier: "fr_FR")))
    }

    func avecHeureActuelle() -> Date {
        let calendrier = Calendar.current
        let heure = calendrier.dateComponents([.hour, .minute, .second], from: .now)
        return calendrier.date(bySettingHour: heure.hour ?? 12, minute: heure.minute ?? 0,
                               second: heure.second ?? 0, of: self) ?? self
    }

    func ajouter(jours: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: jours, to: self) ?? self
    }
}
