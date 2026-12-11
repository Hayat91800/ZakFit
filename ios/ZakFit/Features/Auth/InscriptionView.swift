import SwiftUI

struct InscriptionView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = InscriptionViewModel()

    var body: some View {
        Group {
            if let utilisateur = viewModel.utilisateurCree {
                CompteCreeView(prenom: utilisateur.prenom) {
                    // On ouvre la session seulement ici : RootView bascule alors sur l'onboarding.
                    session.ouvrirSession(utilisateur, onboardingTermine: false)
                }
            } else {
                formulaire
            }
        }
        .background(AppColor.bgApp)
        .navigationTitle(viewModel.utilisateurCree == nil ? "Créer un compte" : "")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.utilisateurCree != nil)
    }

    private var formulaire: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s24) {
                Text("Rejoignez ZakFit et gardez vos données synchronisées sur tous vos appareils.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textSecondary)

                if let message = viewModel.messageErreur {
                    AlertBanner(titre: "Création impossible", message: message, variante: .error)
                }

                VStack(spacing: 14) {
                    HStack(alignment: .top, spacing: AppSpacing.s12) {
                        FormField(libelle: "Nom", placeholder: "Durand",
                                  texte: $viewModel.nom,
                                  messageErreur: viewModel.erreurNom,
                                  majuscules: .words)
                        FormField(libelle: "Prénom", placeholder: "Camille",
                                  texte: $viewModel.prenom,
                                  messageErreur: viewModel.erreurPrenom,
                                  majuscules: .words)
                    }
                    FormField(libelle: "Email", placeholder: "prenom@exemple.com",
                              texte: $viewModel.email,
                              messageErreur: viewModel.erreurEmail,
                              typeClavier: .emailAddress,
                              majuscules: .never)
                    FormField(libelle: "Mot de passe", placeholder: "Votre mot de passe",
                              texte: $viewModel.motDePasse,
                              messageAide: "8 caractères minimum, avec une majuscule, un chiffre et un caractère spécial.",
                              messageErreur: viewModel.erreurMotDePasse,
                              estSecurise: true,
                              majuscules: .never)
                    FormField(libelle: "Confirmation du mot de passe", placeholder: "Répétez le mot de passe",
                              texte: $viewModel.confirmation,
                              messageErreur: viewModel.erreurConfirmation,
                              estSecurise: true,
                              majuscules: .never)
                }

                AppButton(titre: "Créer mon compte", estActif: viewModel.boutonActif) {
                    Task { await viewModel.sInscrire() }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: AppSpacing.s4) {
                Text("Déjà inscrit ?")
                    .foregroundStyle(AppColor.textSecondary)
                Button("Se connecter") { dismiss() }
                    .foregroundStyle(AppColor.textBrand)
            }
            .font(AppFont.subheadSemibold)
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppColor.bgApp)
        }
    }
}

#Preview {
    NavigationStack {
        InscriptionView()
    }
    .environment(SessionStore())
}
