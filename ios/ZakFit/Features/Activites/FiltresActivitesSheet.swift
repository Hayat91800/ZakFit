import SwiftUI

struct FiltresActivitesSheet: View {
    @Binding var filtre: FiltreActivites
    @Environment(\.dismiss) private var dismiss

    @State private var brouillon: FiltreActivites
    @State private var dateChoisie = Date.now

    init(filtre: Binding<FiltreActivites>) {
        _filtre = filtre
        _brouillon = State(initialValue: filtre.wrappedValue)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                Text("Filtrer les activités")
                    .font(AppFont.title3)
                    .foregroundStyle(AppColor.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, AppSpacing.s20)

                groupe("Type d’activité") {
                    AppChip(titre: "Tous", estSelectionne: brouillon.type == nil) { brouillon.type = nil }
                    ForEach(TypeActivite.allCases) { type in
                        AppChip(titre: type.libelle, estSelectionne: brouillon.type == type) { brouillon.type = type }
                    }
                }

                groupe("Durée des séances") {
                    ForEach(FiltreActivites.Duree.allCases, id: \.self) { duree in
                        AppChip(titre: duree.libelle, estSelectionne: brouillon.duree == duree) { brouillon.duree = duree }
                    }
                }

                groupe("Période") {
                    AppChip(titre: "Toutes", estSelectionne: brouillon.periode == .toutes) { brouillon.periode = .toutes }
                    AppChip(titre: "Cette semaine", estSelectionne: brouillon.periode == .semaine) { brouillon.periode = .semaine }
                    AppChip(titre: "Ce mois-ci", estSelectionne: brouillon.periode == .mois) { brouillon.periode = .mois }
                    AppChip(titre: "Choisir une date…", estSelectionne: brouillon.periode.estDate) {
                        brouillon.periode = .date(dateChoisie)
                    }
                }
                if brouillon.periode.estDate {
                    DateField(libelle: "Date", date: $dateChoisie)
                }

                AppButton(titre: "Appliquer les filtres") {
                    filtre = brouillon
                    dismiss()
                }
                AppButton(titre: "Réinitialiser", style: .secondary) {
                    // Le tri choisi dans la liste est conservé.
                    brouillon = FiltreActivites(tri: filtre.tri)
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .onChange(of: dateChoisie) { _, nouvelle in
            if brouillon.periode.estDate { brouillon.periode = .date(nouvelle) }
        }
        .presentationDetents([.large])
    }

    private func groupe<Contenu: View>(_ titre: String, @ViewBuilder contenu: () -> Contenu) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            Text(titre)
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(AppColor.textSecondary)
            FlowLayout(espacement: AppSpacing.s8) {
                contenu()
            }
        }
    }
}
