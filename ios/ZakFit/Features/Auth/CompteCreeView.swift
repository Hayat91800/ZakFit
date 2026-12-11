import SwiftUI

struct CompteCreeView: View {
    let prenom: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(AppColor.iconSuccess)

            Text("Bienvenue, \(prenom) !")
                .font(AppFont.title2)
                .foregroundStyle(AppColor.textPrimary)

            Text("Votre compte est créé. Configurons votre profil en quelques étapes pour personnaliser vos objectifs.")
                .font(AppFont.body)
                .foregroundStyle(AppColor.textSecondary)

            Spacer()

            AppButton(titre: "Configurer mon profil", action: action)
        }
        .padding(.horizontal, AppSpacing.s24)
        .padding(.top, AppSpacing.s48)
        .padding(.bottom, AppSpacing.s24)
    }
}

#Preview {
    CompteCreeView(prenom: "Camille") {}
        .background(AppColor.bgApp)
}
