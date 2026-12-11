import SwiftUI
import Charts

struct DashboardView: View {
    @Environment(SessionStore.self) private var session
    @Environment(ObjectifStore.self) private var objectifStore
    @Environment(JournalStore.self) private var journal
    @Environment(NotificationStore.self) private var notifications

    var onAfficherProfil: () -> Void = {}

    @State private var feuille: Feuille?

    private enum Feuille: String, Identifiable {
        case repas, activite
        var id: String { rawValue }
    }

    private var resume: DashboardResume {
        DashboardResume(journal: journal, objectif: objectifStore.caloriesJournalieres)
    }

    private var estNouveauCompte: Bool {
        journal.estCharge && journal.repas.isEmpty && journal.activites.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    entete
                    actionsRapides
                    carteCalories
                    activiteDuJour
                    if estNouveauCompte {
                        carteBienvenue
                    } else {
                        carteSemaine
                    }
                }
                .padding(.horizontal, AppSpacing.s20)
                .padding(.top, AppSpacing.s8)
                .padding(.bottom, AppSpacing.s24)
            }
            .background(AppColor.bgApp)
            .toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .top) { banniere }
            .animation(.spring(duration: 0.4), value: notifications.banniere)
            .sheet(item: $feuille) { feuille in
                switch feuille {
                case .repas:    NavigationStack { AjouterRepasView(estPresente: true) }
                case .activite: NavigationStack { ActiviteFormulaireView(estPresente: true) }
                }
            }
        }
    }

    private var entete: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(Date.now.jourComplet)
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textSecondary)
                Text("Bonjour, \(session.utilisateur?.prenom ?? "")")
                    .font(AppFont.title1)
                    .foregroundStyle(AppColor.textPrimary)
            }
            Spacer()

            NavigationLink {
                NotificationsView()
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(AppColor.iconPrimary)
                        .frame(width: 40, height: 40)
                        .background(AppColor.bgSurface, in: Circle())
                    if notifications.nombreNonLues > 0 {
                        Circle()
                            .fill(AppColor.bgBrand)
                            .frame(width: 9, height: 9)
                            .offset(x: -2, y: 2)
                    }
                }
            }

            Button(action: onAfficherProfil) {
                AppAvatar(initiales: session.utilisateur?.initiales ?? "")
            }
            .buttonStyle(.plain)
        }
    }

    private var actionsRapides: some View {
        HStack(spacing: 10) {
            AppButton(titre: "Repas", size: .small) { feuille = .repas }
            AppButton(titre: "Activité", style: .secondary, size: .small) { feuille = .activite }
        }
    }

    private var carteCalories: some View {
        let resume = self.resume
        return AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                HStack(spacing: AppSpacing.s16) {
                    CalorieRing(valeur: resume.caloriesConsommees, progression: resume.progression)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Calories du jour")
                            .font(AppFont.headline)
                            .foregroundStyle(AppColor.textPrimary)
                        Text(resume.texteObjectif)
                            .font(AppFont.subhead)
                            .foregroundStyle(AppColor.textSecondary)
                        AppBadge(titre: resume.titreBadge, variante: resume.varianteBadge)
                    }
                }
                HStack(spacing: 14) {
                    macro("Protéines", resume.proteines, AppColor.dataProtein)
                    macro("Glucides", resume.glucides, AppColor.dataCarbs)
                    macro("Lipides", resume.lipides, AppColor.dataFat)
                }
            }
        }
    }

    private func macro(_ nom: String, _ grammes: Int, _ couleur: Color) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            HStack(spacing: 6) {
                Circle().fill(couleur).frame(width: 8, height: 8)
                Text(nom)
                    .font(AppFont.captionSmall)
                    .foregroundStyle(AppColor.textSecondary)
            }
            Text("\(grammes) g")
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var activiteDuJour: some View {
        let resume = self.resume
        return HStack(spacing: AppSpacing.s12) {
            StatTile(icone: "flame.fill", valeur: resume.caloriesBrulees.enMilliers,
                     libelle: "kcal brûlées")
            StatTile(icone: "timer", valeur: "\(resume.minutesActivite) min",
                     libelle: "d’activité aujourd’hui", accent: .teal)
        }
    }

    private var carteSemaine: some View {
        let resume = self.resume
        return AppCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Calories de la semaine")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                    Spacer()
                    Text("Objectif \(resume.objectif.enMilliers)")
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textTertiary)
                }

                Chart(resume.semaine) { jour in
                    BarMark(x: .value("Jour", jour.date, unit: .day),
                            y: .value("Calories", jour.calories))
                        .foregroundStyle(AppColor.dataConsumed)
                        .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                    }
                }
                .chartYAxis(.hidden)
                .chartYScale(domain: 0...Double(max(resume.objectif, 1)) * 1.2)
                .environment(\.locale, Locale(identifier: "fr_FR"))
                .frame(height: 110)

                NavigationLink {
                    HistoriqueView()
                } label: {
                    Text("Voir l’historique  ›")
                        .font(AppFont.footnoteSemibold)
                        .foregroundStyle(AppColor.textBrand)
                }
            }
        }
    }

    private var carteBienvenue: some View {
        AppCard(style: .brand) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Bienvenue sur ZakFit !")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary)
                Text("Ajoutez votre premier repas ou votre première activité : vos statistiques et vos graphiques apparaîtront ici.")
                    .font(AppFont.subhead)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
    }


    @ViewBuilder
    private var banniere: some View {
        if let notification = notifications.banniere {
            NotificationBanner(icone: notification.type.icone,
                               titre: notification.titre,
                               message: notification.message) {
                notifications.masquerBanniere()
            }
            .padding(.horizontal, AppSpacing.s12)
            .padding(.top, AppSpacing.s4)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}

#Preview {
    let session = SessionStore()
    session.ouvrirSession(.camille)

    let objectif = ObjectifStore()
    objectif.ajouter(.exemple)

    let journal = JournalStore()
    journal.estCharge = true

    return DashboardView()
        .environment(session)
        .environment(objectif)
        .environment(journal)
        .environment(NotificationStore())
}
