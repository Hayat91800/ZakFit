//
//  AppButton.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct AppButton: View {

    enum Style { case primary, secondary, ghost, danger }
    enum Size  { case large, small }

    let titre: String
    var style: Style = .primary
    var size: Size = .large
    var estActif: Bool = true
    var pleineLargeur: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(titre)
                .font(size == .large ? AppFont.buttonLarge : AppFont.buttonSmall)
                .foregroundStyle(couleurTexte)
                .padding(.horizontal, size == .large ? AppSpacing.s24 : AppSpacing.s16)
                .frame(maxWidth: pleineLargeur ? CGFloat.infinity : nil)
                .frame(height: size == .large ? 54 : 40)
                .background(couleurFond, in: RoundedRectangle(cornerRadius: AppRadius.lg))
                .overlay {
                    if let couleurBordure {
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .stroke(couleurBordure, lineWidth: 1)
                    }
                }
                .contentShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        }
        .buttonStyle(AppButtonPressStyle())
        .disabled(!estActif)
    }

    private var couleurFond: Color {
        guard estActif else { return style == .ghost ? .clear : AppColor.bgDisabled }
        switch style {
        case .primary:   return AppColor.bgBrand
        case .secondary: return AppColor.bgBrandSubtle
        case .ghost:     return .clear
        case .danger:    return AppColor.bgErrorSubtle
        }
    }

    private var couleurTexte: Color {
        guard estActif else { return AppColor.textDisabled }
        switch style {
        case .primary:   return AppColor.textOnBrand
        case .secondary: return AppColor.textBrand
        case .ghost:     return AppColor.textPrimary
        case .danger:    return AppColor.textError
        }
    }

    private var couleurBordure: Color? {
        guard style == .ghost else { return nil }
        return estActif ? AppColor.borderStrong : AppColor.borderDefault
    }
}

private struct AppButtonPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

#Preview("Boutons") {
    ScrollView {
        VStack(spacing: AppSpacing.s12) {
            AppButton(titre: "Continuer") {}
            AppButton(titre: "Continuer", style: .secondary) {}
            AppButton(titre: "Continuer", style: .ghost) {}
            AppButton(titre: "Supprimer", style: .danger) {}
            AppButton(titre: "Continuer", estActif: false) {}
            AppButton(titre: "Continuer", style: .ghost, estActif: false) {}
            AppButton(titre: "Petit", size: .small, pleineLargeur: false) {}
        }
        .padding()
    }
    .background(AppColor.bgApp)
}
