//
//  StatTile.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct StatTile: View {

    let icone: String          
    let valeur: String
    let libelle: String
    var accent: AppAccent = .brand

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            Image(systemName: icone)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(accent.icone)
                .frame(width: 36, height: 36)
                .background(accent.fond, in: RoundedRectangle(cornerRadius: AppRadius.sm))

            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(valeur)
                    .font(AppFont.numberMedium)
                    .foregroundStyle(AppColor.textPrimary)
                Text(libelle)
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
        .padding(AppSpacing.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }
}

#Preview("Tuiles de statistiques") {
    HStack(spacing: AppSpacing.s12) {
        StatTile(icone: "flame.fill", valeur: "480", libelle: "kcal brûlées")
        StatTile(icone: "clock.fill", valeur: "52 min", libelle: "d'activité aujourd'hui", accent: .teal)
    }
    .padding()
    .background(AppColor.bgApp)
}
