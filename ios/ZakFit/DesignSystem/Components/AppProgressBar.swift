//
//  AppProgressBar.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppProgressBar: View {

    var valeur: Double
    var couleur: Color = AppColor.dataConsumed

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(AppColor.dataTrack)
                Capsule()
                    .fill(couleur)
                    .frame(width: geo.size.width * min(max(valeur, 0), 1))
            }
        }
        .frame(height: 8)
    }
}

#Preview("Barres de progression") {
    VStack(spacing: AppSpacing.s16) {
        AppProgressBar(valeur: 0.62)
        AppProgressBar(valeur: 0.4, couleur: AppColor.dataCarbs)
        AppProgressBar(valeur: 0.8, couleur: AppColor.dataFat)
        AppProgressBar(valeur: 1.3, couleur: AppColor.dataBurned)
    }
    .padding()
    .background(AppColor.bgApp)
}
