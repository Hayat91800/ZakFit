import SwiftUI

extension TypeActivite {
    var accent: AppAccent {
        switch self {
        case .cardio:      return .brand
        case .musculation: return .teal
        case .yoga:        return .indigo
        case .marche:      return .neutral
        }
    }
}

struct ActivitesView: View {
    @Environment(JournalStore.self) private var journal

    @State private var filtre = FiltreActivites()
    @State private var afficherFiltres = false
    @State private var afficherAjout = false
    @State private var afficherDate = false
    @State private var dateChoisie = Date.now

    private var resultat: [Activite] { filtre.appliquer(journal.activites) }

    private var groupes: [(jour: Date, activites: [Activite])] {
        let parJour = Dictionary(grouping: resultat) { Calendar.current.startOfDay(for: $0.date) }
        let jours = parJour.keys.sorted { filtre.tri == .anciennes ? $0 < $1 : $0 > $1 }
        return jours.map { (jour: $0, activites: parJour[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s12) {
                    entete
                    chips
                    ligneDate
                    barreOutils
                    contenu
                }
                .padding(.horizontal, AppSpacing.s20)
                .padding(.top, AppSpacing.s8)
                .padding(.bottom, 90)
            }
            .background(AppColor.bgApp)
            .toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .bottomTrailing) { boutonAjout }
            .navigationDestination(for: Activite.self) { activite in
                ActiviteFormulaireView(activite: activite)
            }
            .sheet(isPresented: $afficherAjout) {
                NavigationStack { ActiviteFormulaireView(estPresente: true) }
            }
            .sheet(isPresented: $afficherFiltres) {
                FiltresActivitesSheet(filtre: $filtre)
            }
            .sheet(isPresented: $afficherDate, onDismiss: { filtre.periode = .date(dateChoisie) }) {
                ChoixDateSheet(titre: "Aller à une date", date: $dateChoisie)
            }
        }
    }

    private var entete: some View {
        HStack(spacing: AppSpacing.s8) {
            Text("Activités")
                .font(AppFont.titleLarge)
                .foregroundStyle(AppColor.textPrimary)
            Spacer()
            NavigationLink {
                ObjectifsActiviteView()
            } label: {
                Text("Objectifs")
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(AppColor.textPrimary)
                    .padding(.horizontal, AppSpacing.s16)
                    .frame(height: 40)
                    .background(AppColor.bgSurface, in: Capsule())
                    .overlay(Capsule().stroke(AppColor.borderStrong, lineWidth: 1))
            }
            Button { afficherDate = true } label: {
                Image(systemName: "calendar")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppColor.iconPrimary)
                    .frame(width: 40, height: 40)
                    .background(AppColor.bgSurface, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.s8) {
                AppChip(titre: "Tout", estSelectionne: filtre.type == nil) { filtre.type = nil }
                ForEach(TypeActivite.allCases) { type in
                    AppChip(titre: type.libelle, estSelectionne: filtre.type == type) { filtre.type = type }
                }
            }
        }
    }

    private var ligneDate: some View {
        Button { afficherDate = true } label: {
            HStack(spacing: AppSpacing.s8) {
                Image(systemName: "calendar")
                    .foregroundStyle(AppColor.iconSecondary)
                if case .date(let jour) = filtre.periode {
                    Text("Activités du \(jour.dateLongue)")
                        .font(AppFont.subhead)
                        .foregroundStyle(AppColor.textPrimary)
                } else {
                    Text("Rechercher une date (ex. 15 octobre)")
                        .font(AppFont.subhead)
                        .foregroundStyle(AppColor.textTertiary)
                }
                Spacer()
                if filtre.periode.estDate {
                    Button { filtre.periode = .toutes } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppColor.iconDisabled)
                    }
                    .buttonStyle(.plain)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColor.iconPrimary)
                }
            }
            .padding(.horizontal, AppSpacing.s12)
            .frame(height: 48)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.md))
            .overlay(RoundedRectangle(cornerRadius: AppRadius.md).stroke(AppColor.borderDefault, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var barreOutils: some View {
        HStack {
            Text("\(resultat.count) séance\(resultat.count > 1 ? "s" : "")")
                .font(AppFont.footnote)
                .foregroundStyle(AppColor.textSecondary)
            Spacer()
            Button { afficherFiltres = true } label: {
                Label(filtre.nombreFiltres > 0 ? "Filtrer (\(filtre.nombreFiltres))" : "Filtrer",
                      systemImage: "line.3.horizontal.decrease")
                    .font(AppFont.footnoteSemibold)
                    .foregroundStyle(AppColor.textBrand)
            }
            Menu {
                ForEach(FiltreActivites.Tri.allCases, id: \.self) { tri in
                    Button {
                        filtre.tri = tri
                    } label: {
                        if filtre.tri == tri {
                            Label(tri.libelle, systemImage: "checkmark")
                        } else {
                            Text(tri.libelle)
                        }
                    }
                }
            } label: {
                Label("Trier", systemImage: "arrow.up.arrow.down")
                    .font(AppFont.footnoteSemibold)
                    .foregroundStyle(AppColor.textBrand)
            }
            .padding(.leading, AppSpacing.s8)
        }
    }

    @ViewBuilder
    private var contenu: some View {
        if !journal.estCharge {
            ProgressView().frame(maxWidth: .infinity).padding(.top, AppSpacing.s32)
        } else if resultat.isEmpty {
            EmptyStateView(
                icone: "figure.run",
                titre: "Aucune activité",
                message: filtre.estParDefaut ? "Ajoutez votre première séance pour suivre vos progrès."
                                             : "Aucune activité ne correspond à ces filtres.",
                boutonTitre: filtre.estParDefaut ? "Ajouter une activité" : "Réinitialiser les filtres",
                action: {
                    if filtre.estParDefaut { afficherAjout = true } else { filtre = FiltreActivites() }
                }
            )
        } else if filtre.tri.estParDate {
            ForEach(groupes, id: \.jour) { groupe in
                Text(groupe.jour.titreRelatif)
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(AppColor.textSecondary)
                    .padding(.top, AppSpacing.s4)
                ForEach(groupe.activites) { ligne($0) }
            }
        } else {
            ForEach(resultat) { ligne($0) }
        }
    }

    private func ligne(_ activite: Activite) -> some View {
        NavigationLink(value: activite) {
            AppListItem(
                icone: activite.type.icone,
                titre: activite.nom,
                sousTitre: "\(activite.dureeMinutes) min · \(activite.type.libelle)",
                valeur: activite.caloriesBrulees.map { "\($0)" } ?? "—",
                unite: activite.caloriesBrulees == nil ? nil : "kcal",
                accent: activite.type.accent
            )
        }
        .buttonStyle(.plain)
    }

    private var boutonAjout: some View {
        Button { afficherAjout = true } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColor.textOnBrand)
                .frame(width: 56, height: 56)
                .background(AppColor.bgBrand, in: Circle())
                .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        }
        .padding(.trailing, AppSpacing.s20)
        .padding(.bottom, AppSpacing.s16)
    }
}
