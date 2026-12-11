import SwiftUI

struct ModifierEmailView: View {
    @Environment(SessionStore.self) private var session
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var charge = false
    @State private var erreurEmail: String?
    @State private var messageErreur: String?
    @State private var enCours = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                if let messageErreur {
                    AlertBanner(titre: "Adresse e-mail refusée", message: messageErreur, variante: .error)
                }
                FormField(libelle: "Adresse e-mail", placeholder: "prenom@exemple.com", texte: $email,
                          messageErreur: erreurEmail, typeClavier: .emailAddress, majuscules: .never)
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
        }
        .background(AppColor.bgApp)
        .navigationTitle("Adresse e-mail")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !charge else { return }
            charge = true
            email = session.utilisateur?.email ?? ""
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Enregistrer", estActif: !email.isEmpty && !enCours) {
                Task { await enregistrer() }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }

    private func enregistrer() async {
        guard var u = session.utilisateur else { return }
        messageErreur = nil
        erreurEmail = Validator.isEmailValide(email) ? nil : "Email invalide."
        guard erreurEmail == nil else { return }
        u.email = email.trimmingCharacters(in: .whitespaces).lowercased()
        enCours = true
        defer { enCours = false }
        do {
            try await session.mettreAJour(u)
            toast.afficher("Adresse e-mail mise à jour")
            dismiss()
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
