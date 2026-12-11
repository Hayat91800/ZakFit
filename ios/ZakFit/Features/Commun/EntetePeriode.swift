import SwiftUI

struct EntetePeriode: View {
    let titre: String
    var sousTitre: String = ""
    var suivantActif: Bool = true
    let precedent: () -> Void
    let suivant: () -> Void

    var body: some View {
        HStack {
            bouton("chevron.left", actif: true, action: precedent)
            Spacer()
            VStack(spacing: AppSpacing.s2) {
                Text(titre)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary)
                if !sousTitre.isEmpty {
                    Text(sousTitre)
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                }
            }
            Spacer()
            bouton("chevron.right", actif: suivantActif, action: suivant)
        }
    }

    private func bouton(_ symbole: String, actif: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbole)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(actif ? AppColor.iconPrimary : AppColor.iconDisabled)
                .frame(width: 36, height: 36)
                .background(AppColor.bgSurface, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!actif)
    }
}
