//
//  AppBadge.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppBadge: View {

    enum Variante { case brand, success, warning, error, info, neutral }

    let titre: String
    var variante: Variante = .brand

    var body: some View {
        Text(titre)
            .font(AppFont.caption)
            .foregroundStyle(couleurTexte)
            .padding(.horizontal, 10)
            .padding(.vertical, AppSpacing.s4)
            .background(couleurFond, in: Capsule())
    }

    private var couleurFond: Color {
        switch variante {
        case .brand:   return AppColor.bgBrandSubtle
        case .success: return AppColor.bgSuccessSubtle
        case .warning: return AppColor.bgWarningSubtle
        case .error:   return AppColor.bgErrorSubtle
        case .info:    return AppColor.bgInfoSubtle
        case .neutral: return AppColor.bgMuted
        }
    }

    private var couleurTexte: Color {
        switch variante {
        case .brand:   return AppColor.textBrand
        case .success: return AppColor.textSuccess
        case .warning: return AppColor.textWarning
        case .error:   return AppColor.textError
        case .info:    return AppColor.textInfo
        case .neutral: return AppColor.textSecondary
        }
    }
}

#Preview("Badges") {
    HStack {
        AppBadge(titre: "Actif")
        AppBadge(titre: "Dans l'objectif", variante: .success)
        AppBadge(titre: "À traiter", variante: .warning)
        AppBadge(titre: "Erreur", variante: .error)
        AppBadge(titre: "Info", variante: .info)
        AppBadge(titre: "Nouveau", variante: .neutral)
    }
    .padding()
    .background(AppColor.bgApp)
}
