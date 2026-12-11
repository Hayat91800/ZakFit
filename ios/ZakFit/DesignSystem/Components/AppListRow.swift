//
//  AppListRow.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppListRow: View {

    let icone: String
    let libelle: String
    var valeur: String? = nil
    var estDestructif: Bool = false    
    var afficheChevron: Bool = true

    var body: some View {
        HStack(spacing: AppSpacing.s12) {
            Image(systemName: icone)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(estDestructif ? AppColor.iconError : AppColor.iconBrand)
                .frame(width: 32, height: 32)
                .background(estDestructif ? AppColor.bgErrorSubtle : AppColor.bgBrandSubtle,
                            in: RoundedRectangle(cornerRadius: AppRadius.sm))

            Text(libelle)
                .font(AppFont.body)
                .foregroundStyle(estDestructif ? AppColor.textError : AppColor.textPrimary)

            Spacer(minLength: AppSpacing.s8)

            if let valeur {
                Text(valeur)
                    .font(AppFont.subhead)
                    .foregroundStyle(AppColor.textTertiary)
            }
            if afficheChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColor.iconDisabled)
            }
        }
        .padding(.horizontal, AppSpacing.s16)
        .frame(height: 56)
        .contentShape(Rectangle())
    }
}

#Preview("Lignes de réglage") {
    VStack(spacing: 0) {
        AppListRow(icone: "ruler", libelle: "Taille", valeur: "168 cm")
        Divider()
        AppListRow(icone: "scalemass", libelle: "Poids", valeur: "64 kg")
        Divider()
        AppListRow(icone: "rectangle.portrait.and.arrow.right", libelle: "Se déconnecter",
                   estDestructif: true, afficheChevron: false)
    }
    .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    .padding()
    .background(AppColor.bgApp)
}
