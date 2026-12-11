//
//  AppListItem.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppListItem: View {

    let icone: String                  
    let titre: String
    var sousTitre: String? = nil
    let valeur: String
    var unite: String? = nil
    var accent: AppAccent = .brand

    var body: some View {
        HStack(spacing: AppSpacing.s12) {
            Image(systemName: icone)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(accent.icone)
                .frame(width: 44, height: 44)
                .background(accent.fond, in: RoundedRectangle(cornerRadius: AppRadius.md))

            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(titre)
                    .font(AppFont.bodyMedium)
                    .foregroundStyle(AppColor.textPrimary)
                if let sousTitre {
                    Text(sousTitre)
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textTertiary)
                }
            }

            Spacer(minLength: AppSpacing.s8)

            VStack(alignment: .trailing, spacing: 0) {
                Text(valeur)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary)
                if let unite {
                    Text(unite)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textTertiary)
                }
            }
        }
        .padding(AppSpacing.s12)
        .frame(maxWidth: .infinity)
        .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }
}

#Preview("Éléments de liste") {
    VStack(spacing: AppSpacing.s8) {
        AppListItem(icone: "fork.knife", titre: "Poulet rôti",
                    sousTitre: "150 g · P 47 g · G 0 g · L 5 g", valeur: "248", unite: "kcal")
        AppListItem(icone: "figure.run", titre: "Course à pied",
                    sousTitre: "30 min · Cardio", valeur: "320", unite: "kcal", accent: .teal)
    }
    .padding()
    .background(AppColor.bgApp)
}
