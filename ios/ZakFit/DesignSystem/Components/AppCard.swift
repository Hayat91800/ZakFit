//
//  AppCard.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppCard<Content: View>: View {

    enum Style { case standard, outlined, brand }

    var style: Style = .standard
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(AppSpacing.s16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fond, in: RoundedRectangle(cornerRadius: AppRadius.lg))
            .overlay {
                if style == .outlined {
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(AppColor.borderStrong, lineWidth: 1)
                }
            }
    }

    private var fond: Color {
        style == .brand ? AppColor.bgBrandSubtle : AppColor.bgSurface
    }
}

#Preview("Cartes") {
    VStack(spacing: AppSpacing.s12) {
        AppCard {
            Text("Carte standard").font(AppFont.headline)
        }
        AppCard(style: .outlined) {
            Text("Carte avec contour").font(AppFont.headline)
        }
        AppCard(style: .brand) {
            Text("Carte de la marque").font(AppFont.headline)
        }
    }
    .padding()
    .background(AppColor.bgApp)
}
