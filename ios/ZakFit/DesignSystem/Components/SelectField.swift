import SwiftUI

/// Champ à choix (menu déroulant) : sexe, niveau d'activité…
/// Même apparence qu'un FormField, mais la valeur se choisit dans une liste.
struct SelectField<Valeur: Hashable>: View {

    let libelle: String
    let placeholder: String
    let options: [Valeur]
    @Binding var selection: Valeur?
    let libelleOption: (Valeur) -> String
    var messageAide: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(libelle)
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(AppColor.textSecondary)

            Menu {
                ForEach(options, id: \.self) { option in
                    Button(libelleOption(option)) { selection = option }
                }
            } label: {
                HStack {
                    Text(selection.map(libelleOption) ?? placeholder)
                        .font(AppFont.body)
                        .foregroundStyle(selection == nil ? AppColor.textDisabled : AppColor.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColor.iconSecondary)
                }
                .padding(.horizontal, AppSpacing.s16)
                .frame(height: 54)
                .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .stroke(AppColor.borderStrong, lineWidth: 1)
                )
            }

            if let messageAide {
                Text(messageAide)
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textTertiary)
            }
        }
    }
}

#Preview("Champ à choix") {
    @Previewable @State var sexe: Sexe? = nil
    @Previewable @State var niveau: NiveauActivite? = .modere

    VStack(spacing: AppSpacing.s16) {
        SelectField(libelle: "Sexe", placeholder: "Sélectionner", options: Sexe.allCases,
                    selection: $sexe, libelleOption: { $0.libelle })
        SelectField(libelle: "Niveau d’activité", placeholder: "Sélectionner",
                    options: NiveauActivite.allCases, selection: $niveau,
                    libelleOption: { $0.libelle },
                    messageAide: "Sert à calculer votre objectif calorique quotidien.")
    }
    .padding()
    .background(AppColor.bgApp)
}
