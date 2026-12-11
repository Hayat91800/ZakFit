//
//  Typography.swift
//  ZakFit
//

import SwiftUI

enum AppFont {

    static let displayNumber = Font.system(size: 52, weight: .bold)
    static let numberLarge   = Font.system(size: 40, weight: .bold)
    static let numberMedium  = Font.system(size: 24, weight: .bold)

    static let titleLarge = Font.system(size: 34, weight: .bold)
    static let title1     = Font.system(size: 28, weight: .bold)
    static let title2     = Font.system(size: 22, weight: .bold)
    static let title3     = Font.system(size: 20, weight: .semibold)

    static let headline   = Font.system(size: 17, weight: .semibold)
    static let body       = Font.system(size: 17, weight: .regular)
    static let bodyMedium = Font.system(size: 17, weight: .medium)
    static let callout    = Font.system(size: 16, weight: .regular)

    static let subhead         = Font.system(size: 15, weight: .regular)
    static let subheadSemibold = Font.system(size: 15, weight: .semibold)
    static let footnote         = Font.system(size: 13, weight: .regular)
    static let footnoteSemibold = Font.system(size: 13, weight: .semibold)
    static let caption      = Font.system(size: 12, weight: .medium)
    static let captionSmall = Font.system(size: 11, weight: .semibold)

    static let buttonLarge = Font.system(size: 17, weight: .semibold)
    static let buttonSmall = Font.system(size: 15, weight: .semibold)
}

#Preview("Typographie") {
    VStack(alignment: .leading, spacing: 10) {
        Text("1 420").font(AppFont.numberLarge)
        Text("Bonjour, Camille").font(AppFont.title1)
        Text("Calories du jour").font(AppFont.headline)
        Text("Objectif 2 000 kcal · il vous reste 580 kcal").font(AppFont.subhead)
        Text("Pour 100 g · P 31 g · G 0 g · L 3,6 g").font(AppFont.footnote)
        Text("Se connecter").font(AppFont.buttonLarge)
    }
    .foregroundStyle(AppColor.textPrimary)
    .padding()
}
