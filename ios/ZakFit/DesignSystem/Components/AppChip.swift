//
//  AppChip.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppChip: View {

    let titre: String
    var estSelectionne: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(titre)
                .font(estSelectionne ? AppFont.subheadSemibold : AppFont.subhead)
                .foregroundStyle(estSelectionne ? AppColor.textOnBrand : AppColor.textSecondary)
                .padding(.horizontal, AppSpacing.s16)
                .frame(height: 36)
                .background(estSelectionne ? AppColor.bgBrand : AppColor.bgSurface, in: Capsule())
                .overlay {
                    if !estSelectionne {
                        Capsule().stroke(AppColor.borderStrong, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

#Preview("Chips de filtre") {
    @Previewable @State var filtre = TypeActivite?.none

    ScrollView(.horizontal, showsIndicators: false) {
        HStack {
            AppChip(titre: "Tout", estSelectionne: filtre == nil) { filtre = nil }
            ForEach(TypeActivite.allCases) { type in
                AppChip(titre: type.libelle, estSelectionne: filtre == type) { filtre = type }
            }
        }
        .padding()
    }
    .background(AppColor.bgApp)
}
