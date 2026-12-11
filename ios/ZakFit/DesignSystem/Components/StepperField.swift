//
//  StepperField.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct StepperField: View {

    let libelle: String
    @Binding var valeur: Int
    var unite: String = ""
    var plage: ClosedRange<Int> = 0...10_000
    var pas: Int = 1

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(libelle)
                    .font(AppFont.footnoteSemibold)
                    .foregroundStyle(AppColor.textSecondary)
                Text([String(valeur), unite].filter { !$0.isEmpty }.joined(separator: " "))
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary)
            }

            Spacer()

            HStack(spacing: AppSpacing.s8) {
                bouton(symbole: "minus", variation: -pas)
                bouton(symbole: "plus", variation: pas)
            }
        }
        .padding(.horizontal, AppSpacing.s16)
        .frame(height: 64)
        .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.md))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .stroke(AppColor.borderStrong, lineWidth: 1)
        )
    }

    private func bouton(symbole: String, variation: Int) -> some View {
        let nouvelleValeur = valeur + variation
        let estPossible = plage.contains(nouvelleValeur)

        return Button {
            valeur = nouvelleValeur
        } label: {
            Image(systemName: symbole)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(estPossible ? AppColor.textBrand : AppColor.textDisabled)
                .frame(width: 36, height: 36)
                .background(estPossible ? AppColor.bgBrandSubtle : AppColor.bgDisabled, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!estPossible)
    }
}

#Preview("Compteurs") {
    @Previewable @State var seances = 4
    @Previewable @State var duree = 45

    VStack(spacing: AppSpacing.s12) {
        StepperField(libelle: "Séances par semaine", valeur: $seances, unite: "séances", plage: 1...14)
        StepperField(libelle: "Durée d'une séance", valeur: $duree, unite: "min", plage: 5...300, pas: 5)
    }
    .padding()
    .background(AppColor.bgApp)
}
