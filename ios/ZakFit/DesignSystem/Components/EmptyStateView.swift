//
//  EmptyStateView.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct EmptyStateView: View {

    let icone: String
    let titre: String
    let message: String
    var boutonTitre: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AppSpacing.s16) {
            Image(systemName: icone)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(AppColor.iconBrand)
                .frame(width: 72, height: 72)
                .background(AppColor.bgBrandSubtle, in: Circle())

            VStack(spacing: AppSpacing.s8) {
                Text(titre)
                    .font(AppFont.title3)
                    .foregroundStyle(AppColor.textPrimary)
                Text(message)
                    .font(AppFont.subhead)
                    .foregroundStyle(AppColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if let boutonTitre, let action {
                AppButton(titre: boutonTitre, size: .small, pleineLargeur: false, action: action)
            }
        }
        .padding(AppSpacing.s32)
        .frame(maxWidth: .infinity)
    }
}

#Preview("État vide") {
    EmptyStateView(
        icone: "figure.run",
        titre: "Aucune activité",
        message: "Enregistrez votre première séance pour suivre votre progression.",
        boutonTitre: "Ajouter une activité"
    ) {}
    .background(AppColor.bgApp)
}
