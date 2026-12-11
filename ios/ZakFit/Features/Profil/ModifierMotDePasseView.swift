import SwiftUI

struct ModifierMotDePasseView: View {
    @Environment(SessionStore.self) private var session
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var actuel = ""
    @State private var nouveau = ""
    @State private var confirmation = ""
    @State private var erreurActuel: String?
    @State private var erreurNouveau: String?
    @State private var erreurConfirmation: String?
    @State private var messageErreur: String?
    @State private var enCours = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                if let messageErreur {
                    AlertBanner(titre: "Modification impossible", message: messageErreur, variante: .error)
                }
                FormField(libelle: "Mot de passe actuel", placeholder: "Votre mot de passe actuel",
                          texte: $actuel, messageErreur: erreurActuel, estSecurise: true, majuscules: .never)
                FormField(libelle: "Nouveau mot de passe", placeholder: "Saisissez un nouveau mot de passe",
                          texte: $nouveau, messageErreur: erreurNouveau, estSecurise: true, majuscules: .never)
                FormField(libelle: "Confirmation du nouveau mot de passe", placeholder: "Saisissez-le à nouveau",
                          texte: $confirmation, messageErreur: erreurConfirmation, estSecurise: true, majuscules: .never)
                VStack(alignment: .leading, spacing: AppSpacing.s8) {
                    regle("8 caractères minimum", Validator.isLongueurSuffisante(nouveau))
                    regle("Une lettre majuscule", Validator.hasMajuscule(nouveau))
                    regle("Un chiffre", Validator.hasChiffre(nouveau))
                    regle("Un caractère spécial (! ? @ # …)", Validator.hasCaractereSpecial(nouveau))
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .navigationTitle("Mot de passe")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Enregistrer",
                      estActif: !actuel.isEmpty && !nouveau.isEmpty && !confirmation.isEmpty && !enCours) {
                Task { await enregistrer() }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }

    private func regle(_ texte: String, _ respectee: Bool) -> some View {
        HStack(spacing: AppSpacing.s8) {
            Image(systemName: respectee ? "checkmark.circle.fill" : "minus")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(respectee ? AppColor.iconSuccess : AppColor.iconDisabled)
            Text(texte)
                .font(AppFont.footnote)
                .foregroundStyle(respectee ? AppColor.textSuccess : AppColor.textTertiary)
        }
    }

    private func enregistrer() async {
        messageErreur = nil
        erreurActuel = actuel.isEmpty ? "Saisissez votre mot de passe actuel." : nil
        erreurNouveau = Validator.isPasswordValide(nouveau) ? nil : "Le mot de passe ne respecte pas les règles ci-dessous."
        erreurConfirmation = nouveau == confirmation ? nil : "Les mots de passe ne correspondent pas."
        guard erreurActuel == nil, erreurNouveau == nil, erreurConfirmation == nil else { return }
        enCours = true
        defer { enCours = false }
        do {
            try await session.changerMotDePasse(actuel: actuel, nouveau: nouveau)
            toast.afficher("Mot de passe mis à jour")
            dismiss()
        } catch {
            // Ex. « Le mot de passe actuel est incorrect. » (renvoyé par l'API)
            messageErreur = error.localizedDescription
        }
    }
}
