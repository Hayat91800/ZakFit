import SwiftUI

struct ValeursNutritionnellesCard: View {
    let titre: String
    var note: String? = nil
    let calories: Double
    let proteines: Double
    let glucides: Double
    let lipides: Double

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack {
                    Text(titre)
                        .font(AppFont.subheadSemibold)
                        .foregroundStyle(AppColor.textPrimary)
                    Spacer()
                    if let note {
                        Text(note)
                            .font(AppFont.footnote)
                            .foregroundStyle(AppColor.textTertiary)
                    }
                }
                HStack(alignment: .top, spacing: AppSpacing.s8) {
                    valeur("Calories", "\(Int(calories.rounded())) kcal", AppColor.dataConsumed)
                    valeur("Protéines", "\(proteines.enDecimale) g", AppColor.dataProtein)
                    valeur("Glucides", "\(glucides.enDecimale) g", AppColor.dataCarbs)
                    valeur("Lipides", "\(lipides.enDecimale) g", AppColor.dataFat)
                }
            }
        }
    }

    private func valeur(_ nom: String, _ texte: String, _ couleur: Color) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            HStack(spacing: AppSpacing.s4) {
                Circle().fill(couleur).frame(width: 7, height: 7)
                Text(nom)
                    .font(AppFont.captionSmall)
                    .foregroundStyle(AppColor.textSecondary)
            }
            Text(texte)
                .font(AppFont.subheadSemibold)
                .foregroundStyle(AppColor.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
