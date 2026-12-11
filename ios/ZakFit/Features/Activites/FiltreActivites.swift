import Foundation

struct FiltreActivites: Equatable {

    enum Duree: CaseIterable {
        case toutes, courte, moyenne, longue

        var libelle: String {
            switch self {
            case .toutes:  return "Toutes"
            case .courte:  return "Moins de 30 min"
            case .moyenne: return "30 à 60 min"
            case .longue:  return "Plus de 60 min"
            }
        }

        func accepte(_ minutes: Int) -> Bool {
            switch self {
            case .toutes:  return true
            case .courte:  return minutes < 30
            case .moyenne: return (30...60).contains(minutes)
            case .longue:  return minutes > 60
            }
        }
    }

    enum Periode: Equatable {
        case toutes, semaine, mois
        case date(Date)

        var estDate: Bool {
            if case .date = self { return true }
            return false
        }
    }

    enum Tri: CaseIterable {
        case recentes, anciennes, dureeDecroissante, dureeCroissante

        var libelle: String {
            switch self {
            case .recentes:          return "Plus récentes d’abord"
            case .anciennes:         return "Plus anciennes d’abord"
            case .dureeDecroissante: return "Durée : de la plus longue à la plus courte"
            case .dureeCroissante:   return "Durée : de la plus courte à la plus longue"
            }
        }

        var estParDate: Bool { self == .recentes || self == .anciennes }
    }

    var type: TypeActivite?
    var duree: Duree = .toutes
    var periode: Periode = .toutes
    var tri: Tri = .recentes

    var nombreFiltres: Int {
        (type != nil ? 1 : 0) + (duree != .toutes ? 1 : 0) + (periode != .toutes ? 1 : 0)
    }

    var estParDefaut: Bool { nombreFiltres == 0 }

    func appliquer(_ activites: [Activite]) -> [Activite] {
        var calendrier = Calendar(identifier: .gregorian)
        calendrier.firstWeekday = 2

        let filtrees = activites.filter { activite in
            if let type, activite.type != type { return false }
            guard duree.accepte(activite.dureeMinutes) else { return false }
            switch periode {
            case .toutes:
                return true
            case .semaine:
                return calendrier.isDate(activite.date, equalTo: .now, toGranularity: .weekOfYear)
            case .mois:
                return calendrier.isDate(activite.date, equalTo: .now, toGranularity: .month)
            case .date(let jour):
                return calendrier.isDate(activite.date, inSameDayAs: jour)
            }
        }

        switch tri {
        case .recentes:          return filtrees.sorted { $0.date > $1.date }
        case .anciennes:         return filtrees.sorted { $0.date < $1.date }
        case .dureeDecroissante: return filtrees.sorted { $0.dureeMinutes > $1.dureeMinutes }
        case .dureeCroissante:   return filtrees.sorted { $0.dureeMinutes < $1.dureeMinutes }
        }
    }
}
