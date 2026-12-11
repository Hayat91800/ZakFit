import SwiftUI

/// Bannière de notification affichée en haut de l'écran (rappel, félicitations, encouragement).
struct NotificationBanner: View {

    let icone: String
    let titre: String
    let message: String
    var horodatage: String = "maintenant"
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: AppSpacing.s12) {
                Image(systemName: icone)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColor.textOnBrand)
                    .frame(width: 36, height: 36)
                    .background(AppColor.bgBrand, in: RoundedRectangle(cornerRadius: AppRadius.sm))

                VStack(alignment: .leading, spacing: AppSpacing.s2) {
                    HStack {
                        Text(titre)
                            .font(AppFont.subheadSemibold)
                            .foregroundStyle(AppColor.textPrimary)
                        Spacer()
                        Text(horodatage)
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textTertiary)
                    }
                    Text(message)
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
            .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview("Bannières") {
    VStack(spacing: AppSpacing.s12) {
        NotificationBanner(icone: "figure.run", titre: "Rappel d’entraînement",
                           message: "N’oubliez pas votre séance de cardio aujourd’hui ! Vous êtes à 80 % de votre objectif hebdomadaire d’activité.")
        NotificationBanner(icone: "star.fill", titre: "Félicitations",
                           message: "Félicitations ! Vous avez perdu 1 kg ce mois-ci, continuez comme ça !")
    }
    .padding()
    .background(AppColor.bgApp)
}
