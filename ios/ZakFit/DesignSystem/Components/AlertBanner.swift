//
//  AlertBanner.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AlertBanner: View {

    enum Variante { case success, warning, info, error }

    let titre: String
    var message: String? = nil
    var variante: Variante = .info

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.s12) {
            Image(systemName: symbole)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(couleurIcone)

            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(titre)
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(couleurTitre)
                if let message {
                    Text(message)
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(couleurFond, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    private var symbole: String {
        switch variante {
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info:    return "lightbulb.fill"
        case .error:   return "exclamationmark.triangle.fill"
        }
    }

    private var couleurFond: Color {
        switch variante {
        case .success: return AppColor.bgSuccessSubtle
        case .warning: return AppColor.bgWarningSubtle
        case .info:    return AppColor.bgInfoSubtle
        case .error:   return AppColor.bgErrorSubtle
        }
    }

    private var couleurTitre: Color {
        switch variante {
        case .success: return AppColor.textSuccess
        case .warning: return AppColor.textWarning
        case .info:    return AppColor.textInfo
        case .error:   return AppColor.textError
        }
    }

    private var couleurIcone: Color {
        switch variante {
        case .success: return AppColor.iconSuccess
        case .warning: return AppColor.iconWarning
        case .info:    return AppColor.iconInfo
        case .error:   return AppColor.iconError
        }
    }
}

#Preview("Bandeaux") {
    VStack(spacing: AppSpacing.s12) {
        AlertBanner(titre: "Repas ajouté", message: "Poulet rôti ajouté au déjeuner.", variante: .success)
        AlertBanner(titre: "Objectif bientôt atteint", message: "Il vous reste 200 kcal.", variante: .warning)
        AlertBanner(titre: "Astuce", message: "Vous pouvez modifier vos objectifs à tout moment.", variante: .info)
        AlertBanner(titre: "E-mail ou mot de passe incorrect", variante: .error)
    }
    .padding()
    .background(AppColor.bgApp)
}
