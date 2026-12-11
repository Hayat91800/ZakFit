import SwiftUI

struct ReglagesNotificationsView: View {
    @State private var viewModel = ReglagesNotificationsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                if let message = viewModel.messageErreur {
                    AlertBanner(titre: "Modification impossible", message: message, variante: .error)
                }
                if viewModel.chargement {
                    ProgressView().frame(maxWidth: .infinity).padding(.top, AppSpacing.s32)
                } else {
                    titreSection("Rappels de progrès")
                    reglage(.entrainement)
                    reglage(.poids)
                    ligneHeure
                    titreSection("Messages")
                    reglage(.messageMotivant)
                    reglage(.messageEncouragement)
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .navigationTitle("Réglages")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.charger() }
    }

    private func titreSection(_ titre: String) -> some View {
        Text(titre)
            .font(AppFont.footnoteSemibold)
            .foregroundStyle(AppColor.textSecondary)
            .padding(.top, AppSpacing.s8)
    }

    private func reglage(_ type: TypeRappel) -> some View {
        let actif = Binding(
            get: { viewModel.estActif(type) },
            set: { nouvelleValeur in Task { await viewModel.definir(type, actif: nouvelleValeur) } }
        )
        return HStack(spacing: AppSpacing.s12) {
            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(type.libelle)
                    .font(AppFont.bodyMedium)
                    .foregroundStyle(AppColor.textPrimary)
                Text(type.description)
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textTertiary)
            }
            Spacer(minLength: AppSpacing.s8)
            Toggle("", isOn: actif)
                .labelsHidden()
                .tint(AppColor.bgBrand)
        }
        .padding(AppSpacing.s12)
        .frame(maxWidth: .infinity)
        .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    @ViewBuilder
    private var ligneHeure: some View {
        if let poids = viewModel.rappel(.poids) {
            let heure = Binding(
                get: { ReglagesNotificationsViewModel.date(depuis: poids.heureRappel) },
                set: { nouvelle in Task { await viewModel.definirHeure(nouvelle) } }
            )
            HStack {
                Text("Heure du rappel")
                    .font(AppFont.bodyMedium)
                    .foregroundStyle(AppColor.textPrimary)
                Spacer()
                DatePicker("", selection: heure, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .tint(AppColor.bgBrand)
                    .environment(\.locale, Locale(identifier: "fr_FR"))
            }
            .padding(.horizontal, AppSpacing.s12)
            .frame(height: 56)
            .frame(maxWidth: .infinity)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
        }
    }
}
