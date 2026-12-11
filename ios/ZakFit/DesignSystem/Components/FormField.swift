//
//  FormField.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct FormField: View {

    let libelle: String
    let placeholder: String
    @Binding var texte: String
    var messageAide: String? = nil
    var messageErreur: String? = nil
    var estSecurise: Bool = false
    var typeClavier: UIKeyboardType = .default
    var majuscules: TextInputAutocapitalization = .sentences
    var estModifiable: Bool = true

    @FocusState private var estEnSaisie: Bool
    @State private var motDePasseVisible = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            Text(libelle)
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(estModifiable ? AppColor.textSecondary : AppColor.textDisabled)

            HStack(spacing: AppSpacing.s8) {
                champ
                    .font(AppFont.body)
                    .foregroundStyle(estModifiable ? AppColor.textPrimary : AppColor.textDisabled)
                    .focused($estEnSaisie)
                    .keyboardType(typeClavier)
                    .textInputAutocapitalization(majuscules)
                    .autocorrectionDisabled()
                    .disabled(!estModifiable)

                if estSecurise {
                    Button {
                        motDePasseVisible.toggle()
                    } label: {
                        Image(systemName: motDePasseVisible ? "eye.slash" : "eye")
                            .foregroundStyle(AppColor.iconSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppSpacing.s16)
            .frame(height: 54)
            .background(estModifiable ? AppColor.bgSurface : AppColor.bgSubtle,
                        in: RoundedRectangle(cornerRadius: AppRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(couleurBordure, lineWidth: epaisseurBordure)
            )

            if let message = messageErreur ?? messageAide {
                Text(message)
                    .font(AppFont.footnote)
                    .foregroundStyle(messageErreur != nil ? AppColor.textError : AppColor.textTertiary)
            }
        }
    }

    @ViewBuilder
    private var champ: some View {
        if estSecurise && !motDePasseVisible {
            SecureField(placeholder, text: $texte)
        } else {
            TextField(placeholder, text: $texte)
        }
    }

    private var couleurBordure: Color {
        if messageErreur != nil { return AppColor.borderError }
        if estEnSaisie { return AppColor.borderFocus }
        return estModifiable ? AppColor.borderStrong : AppColor.borderDefault
    }

    private var epaisseurBordure: CGFloat {
        (messageErreur != nil || estEnSaisie) ? 2 : 1
    }
}

#Preview("Champs") {
    @Previewable @State var vide = ""
    @Previewable @State var email = "camille.durand@email.fr"
    @Previewable @State var motDePasse = "zakfit"
    @Previewable @State var desactive = "Non modifiable"

    ScrollView {
        VStack(spacing: AppSpacing.s16) {
            FormField(libelle: "Email", placeholder: "prenom@exemple.fr", texte: $vide,
                      messageAide: "Nous ne partagerons jamais votre adresse.",
                      typeClavier: .emailAddress, majuscules: .never)
            FormField(libelle: "Email", placeholder: "prenom@exemple.fr", texte: $email,
                      typeClavier: .emailAddress, majuscules: .never)
            FormField(libelle: "Mot de passe", placeholder: "Votre mot de passe", texte: $motDePasse,
                      messageErreur: "8 caractères minimum", estSecurise: true, majuscules: .never)
            FormField(libelle: "Email", placeholder: "", texte: $desactive, estModifiable: false)
        }
        .padding()
    }
    .background(AppColor.bgApp)
}
