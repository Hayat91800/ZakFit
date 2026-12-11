//
//  SegmentedPicker.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct SegmentedPicker<Valeur: Hashable>: View {

    let options: [Valeur]
    @Binding var selection: Valeur
    let libelle: (Valeur) -> String

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let estSelectionne = option == selection
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selection = option
                    }
                } label: {
                    Text(libelle(option))
                        .font(estSelectionne ? AppFont.subheadSemibold : AppFont.subhead)
                        .foregroundStyle(estSelectionne ? AppColor.textPrimary : AppColor.textSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(estSelectionne ? AppColor.bgSurface : Color.clear,
                                    in: RoundedRectangle(cornerRadius: AppRadius.sm))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(AppColor.bgMuted, in: RoundedRectangle(cornerRadius: AppRadius.md))
    }
}

#Preview("Segments") {
    @Previewable @State var mode = ModeCalcul.automatique
    @Previewable @State var periode = "Semaine"

    VStack(spacing: AppSpacing.s16) {
        SegmentedPicker(options: ModeCalcul.allCases, selection: $mode) { $0.libelle }
        SegmentedPicker(options: ["Semaine", "Mois"], selection: $periode) { $0 }
    }
    .padding()
    .background(AppColor.bgApp)
}
