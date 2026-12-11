import Foundation

extension Int {
    // 1420 → « 1 420 ».
    var enMilliers: String {
        formatted(.number.grouping(.automatic).locale(Locale(identifier: "fr_FR")))
    }
}

extension String {
    // « vendredi 20 novembre » → « Vendredi 20 novembre ».
    var premiereLettreEnMajuscule: String {
        prefix(1).uppercased() + dropFirst()
    }
}

extension Date {
    // « Vendredi 20 novembre »
    var jourComplet: String {
        formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "fr_FR")))
            .premiereLettreEnMajuscule
    }
}
