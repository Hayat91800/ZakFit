import SwiftUI

struct HistoriqueView: View {
    enum Portee: CaseIterable {
        case semaine, mois
        var libelle: String { self == .semaine ? "Semaine" : "Mois" }
    }

    @Environment(JournalStore.self) private var journal
    @Environment(ObjectifStore.self) private var objectifStore

    @State private var portee: Portee
    @State private var reference: Date

    init(portee: Portee = .semaine, reference: Date = .now) {
        _portee = State(initialValue: portee)
        _reference = State(initialValue: reference)
    }

    private let francais = Locale(identifier: "fr_FR")

    private var calendrier: Calendar {
        var calendrier = Calendar(identifier: .gregorian)
        calendrier.firstWeekday = 2
        return calendrier
    }
    
    private var debut: Date {
        switch portee {
        case .semaine: return calendrier.dateInterval(of: .weekOfYear, for: reference)?.start ?? reference
        case .mois:    return calendrier.dateInterval(of: .month, for: reference)?.start ?? reference
        }
    }

    private var jours: [Date] {
        let nombre = portee == .semaine ? 7 : (calendrier.range(of: .day, in: .month, for: reference)?.count ?? 30)
        return (0..<nombre).compactMap { calendrier.date(byAdding: .day, value: $0, to: debut) }
    }

    private var joursEcoules: [Date] { jours.filter { $0 <= .now } }
    private var estPeriodeEnCours: Bool { jours.contains { calendrier.isDateInToday($0) } }

    private var titre: String {
        switch portee {
        case .semaine:
            let fin = jours.last ?? debut
            return libelleSemaine(debut, fin)
        case .mois:
            return debut.formatted(.dateTime.month(.wide).year().locale(francais)).premiereLettreEnMajuscule
        }
    }

    private var sousTitre: String {
        guard estPeriodeEnCours else { return "" }
        return portee == .semaine ? "Semaine en cours" : "Mois en cours"
    }

    private func libelleSemaine(_ debut: Date, _ fin: Date) -> String {
        if calendrier.isDate(debut, equalTo: fin, toGranularity: .month) {
            let numero = debut.formatted(.dateTime.day().locale(francais))
            return "\(numero) – \(fin.formatted(.dateTime.day().month(.wide).locale(francais)))"
        }
        return "\(debut.jourMoisCourt) – \(fin.jourMoisCourt)"
    }

    private func deplacer(_ sens: Int) {
        if portee == .semaine {
            reference = reference.ajouter(jours: 7 * sens)
        } else {
            reference = calendrier.date(byAdding: .month, value: sens, to: reference) ?? reference
        }
    }

    private func totaux(_ jours: [Date]) -> (consommees: Int, brulees: Int, seances: Int) {
        let consommees = jours.reduce(0.0) { $0 + journal.calories(le: $1) }
        let brulees = jours.reduce(0) { $0 + journal.caloriesBrulees(le: $1) }
        let seances = jours.reduce(0) { $0 + journal.activites(le: $1).count }
        return (Int(consommees.rounded()), brulees, seances)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack(spacing: AppSpacing.s8) {
                    ForEach(Portee.allCases, id: \.self) { option in
                        AppChip(titre: option.libelle, estSelectionne: portee == option) {
                            portee = option
                            reference = .now
                        }
                    }
                }
                EntetePeriode(titre: titre, sousTitre: sousTitre, suivantActif: !estPeriodeEnCours,
                              precedent: { deplacer(-1) }, suivant: { deplacer(1) })
                carteBilan
                if portee == .semaine {
                    ForEach(jours, id: \.self) { ligneJour($0) }
                } else {
                    Text("Semaine par semaine")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                        .padding(.top, AppSpacing.s4)
                    ForEach(semaines, id: \.debut) { ligneSemaine($0) }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .navigationTitle("Historique")
        .navigationBarTitleDisplayMode(.large)
    }

    private var carteBilan: some View {
        let t = totaux(jours)
        let moyenne = joursEcoules.isEmpty ? 0 : t.consommees / joursEcoules.count
        return AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack(alignment: .top, spacing: AppSpacing.s16) {
                    indicateur("Consommées", t.consommees.enMilliers, "kcal", AppColor.textPrimary)
                    indicateur("Brûlées", t.brulees.enMilliers, "kcal", AppColor.textTeal)
                    indicateur("Séances", "\(t.seances)", "", AppColor.textPrimary)
                }
                Text("Moyenne \(moyenne.enMilliers) kcal / jour · objectif \(objectifStore.caloriesJournalieres.enMilliers)")
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
    }

    private func indicateur(_ nom: String, _ valeur: String, _ unite: String, _ couleur: Color) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s2) {
            Text(nom)
                .font(AppFont.footnote)
                .foregroundStyle(AppColor.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s2) {
                Text(valeur)
                    .font(AppFont.numberMedium)
                    .foregroundStyle(couleur)
                if !unite.isEmpty {
                    Text(unite)
                        .font(AppFont.captionSmall)
                        .foregroundStyle(AppColor.textTertiary)
                }
            }
        }
    }

    private func ligneJour(_ jour: Date) -> some View {
        let t = totaux([jour])
        let estFutur = jour > .now
        let titreJour = jour.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(francais))
            .premiereLettreEnMajuscule + (calendrier.isDateInToday(jour) ? " · Aujourd’hui" : "")
        let contenu = HStack {
            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(titreJour)
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(estFutur ? AppColor.textDisabled : AppColor.textPrimary)
                Text(estFutur ? "À venir" : (t.seances == 0 ? "Repos" : "\(t.seances) séance\(t.seances > 1 ? "s" : "")"))
                    .font(AppFont.footnote)
                    .foregroundStyle(estFutur ? AppColor.textDisabled : AppColor.textTertiary)
            }
            Spacer()
            if estFutur {
                Text("–").foregroundStyle(AppColor.textDisabled)
            } else {
                VStack(alignment: .trailing, spacing: AppSpacing.s2) {
                    Text("\(t.consommees.enMilliers) kcal")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                    if t.brulees > 0 {
                        Text("\(t.brulees.enMilliers) kcal brûlées")
                            .font(AppFont.captionSmall)
                            .foregroundStyle(AppColor.textTeal)
                    }
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColor.iconDisabled)
            }
        }
        .padding(AppSpacing.s12)
        .frame(maxWidth: .infinity)
        .background(estFutur ? AppColor.bgSubtle : AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
        return Group {
            if estFutur {
                contenu
            } else {
                NavigationLink { HistoriqueJourView(jour: jour) } label: { contenu }
                    .buttonStyle(.plain)
            }
        }
    }

    private struct Semaine {
        let debut: Date
        let jours: [Date]
    }

    private var semaines: [Semaine] {
        let parSemaine = Dictionary(grouping: jours) {
            calendrier.dateInterval(of: .weekOfYear, for: $0)?.start ?? $0
        }
        return parSemaine.keys
            .sorted(by: >)
            .map { Semaine(debut: $0, jours: parSemaine[$0] ?? []) }
            .filter { ($0.jours.first ?? .distantFuture) <= .now }
    }

    private func ligneSemaine(_ semaine: Semaine) -> some View {
        let t = totaux(semaine.jours)
        let premier = semaine.jours.first ?? semaine.debut
        let dernier = semaine.jours.last ?? semaine.debut
        let intitule = premier == dernier ? premier.jourMoisCourt : libelleSemaine(premier, dernier)
        let enCours = semaine.jours.contains { calendrier.isDateInToday($0) }
        return NavigationLink {
            HistoriqueView(portee: .semaine, reference: semaine.debut)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: AppSpacing.s2) {
                    Text(intitule)
                        .font(AppFont.subheadSemibold)
                        .foregroundStyle(AppColor.textPrimary)
                    Text((enCours ? "En cours · " : "") + "\(t.seances) séance\(t.seances > 1 ? "s" : "")")
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textTertiary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: AppSpacing.s2) {
                    Text("\(t.consommees.enMilliers) kcal")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                    if t.brulees > 0 {
                        Text("\(t.brulees.enMilliers) kcal brûlées")
                            .font(AppFont.captionSmall)
                            .foregroundStyle(AppColor.textTeal)
                    }
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColor.iconDisabled)
            }
            .padding(AppSpacing.s12)
            .frame(maxWidth: .infinity)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
        }
        .buttonStyle(.plain)
    }
}
