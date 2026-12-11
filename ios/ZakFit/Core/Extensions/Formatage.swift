import Foundation

extension Int {
    var enMilliers: String {
        formatted(.number.grouping(.automatic).locale(Locale(identifier: "fr_FR")))
    }
}

extension String {
    var premiereLettreEnMajuscule: String {
        prefix(1).uppercased() + dropFirst()
    }
}

extension Date {
    var jourComplet: String {
        formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "fr_FR")))
            .premiereLettreEnMajuscule
    }
}
