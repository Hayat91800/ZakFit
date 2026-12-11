import Foundation

extension Double {
    /// 46.5 → « 46,5 » ; 31.0 → « 31 » (une décimale au maximum).
    var enDecimale: String {
        formatted(.number.grouping(.never).precision(.fractionLength(0...1)).locale(Locale(identifier: "fr_FR")))
    }
}

extension String {
    /// « 64,5 » ou « 64.5 » → 64.5
    var enNombre: Double? {
        Double(trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }
}

extension Date {
    /// « vendredi 20 novembre »
    var jourCompletMinuscule: String {
        formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "fr_FR")))
    }

    /// « Aujourd'hui », « Hier », « Demain », sinon « Mercredi 18 novembre ».
    var titreRelatif: String {
        let calendrier = Calendar.current
        if calendrier.isDateInToday(self) { return "Aujourd’hui" }
        if calendrier.isDateInYesterday(self) { return "Hier" }
        if calendrier.isDateInTomorrow(self) { return "Demain" }
        return jourComplet
    }

    /// « 18 novembre 2026 »
    var dateLongue: String {
        formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "fr_FR")))
    }

    /// « 20 nov. »
    var jourMoisCourt: String {
        formatted(.dateTime.day().month(.abbreviated).locale(Locale(identifier: "fr_FR")))
    }

    /// Ce jour-là, à l'heure qu'il est (pour un repas ou une activité ajouté un autre jour).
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
