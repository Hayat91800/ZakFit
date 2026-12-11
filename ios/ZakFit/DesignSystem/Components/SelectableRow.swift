import SwiftUI

/// Ligne de choix avec coche, à empiler dans une carte (objectif, préférences, filtres…).
struct SelectableRow: View {

    let titre: String
    var sousTitre: String? = nil
    var estSelectionne: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.s12) {
                VStack(alignment: .leading, spacing: AppSpacing.s2) {
                    Text(titre)
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                    if let sousTitre {
                        Text(sousTitre)
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textTertiary)
                    }
                }
                Spacer(minLength: AppSpacing.s8)
                if estSelectionne {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(AppColor.iconBrand)
                }
            }
            .padding(.horizontal, AppSpacing.s16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Lignes de choix") {
    @Previewable @State var choix = "MAINTIEN"

    VStack(spacing: 0) {
        SelectableRow(titre: "Perte de poids", sousTitre: "Déficit calorique modéré",
                      estSelectionne: choix == "PERTE") { choix = "PERTE" }
        Divider().padding(.leading, AppSpacing.s16)
        SelectableRow(titre: "Maintien", sousTitre: "Équilibre énergétique",
                      estSelectionne: choix == "MAINTIEN") { choix = "MAINTIEN" }
    }
    .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    .padding()
    .background(AppColor.bgApp)
}
