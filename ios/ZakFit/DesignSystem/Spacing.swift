//
//  Spacing.swift
//  ZakFit
//

import SwiftUI

enum AppSpacing {
    static let s2: CGFloat  = 2
    static let s4: CGFloat  = 4
    static let s8: CGFloat  = 8
    static let s12: CGFloat = 12
    static let s16: CGFloat = 16
    static let s20: CGFloat = 20
    static let s24: CGFloat = 24
    static let s32: CGFloat = 32
    static let s40: CGFloat = 40
    static let s48: CGFloat = 48
}

enum AppRadius {
    static let xs: CGFloat   = 6
    static let sm: CGFloat   = 8
    static let md: CGFloat   = 12
    static let lg: CGFloat   = 14
    static let xl: CGFloat   = 28
    static let full: CGFloat = 999  
}

// Carte et un bouton

#Preview("Espacements et arrondis") {
    VStack(alignment: .leading, spacing: AppSpacing.s12) {
        Text("Carte")
            .font(AppFont.headline)
            .foregroundStyle(AppColor.textPrimary)
        Text("Padding 16 · arrondi 12")
            .font(AppFont.subhead)
            .foregroundStyle(AppColor.textSecondary)
        Text("Se connecter")
            .font(AppFont.buttonLarge)
            .foregroundStyle(AppColor.textOnBrand)
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.s16)
            .background(AppColor.bgBrand, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }
    .padding(AppSpacing.s16)
    .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.md))
    .padding(AppSpacing.s16)
    .background(AppColor.bgApp)
}
