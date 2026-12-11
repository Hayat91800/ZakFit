//
//  ConnexionView.swift
//  ZakFit
//
//  Created by apprenant144 on 28/11/2026.
//

import SwiftUI

struct ConnexionView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = ConnexionViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s24) {
                    HStack {
                        Image(.logoZakFit)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 40)
                    }
                    
                    VStack(alignment: .leading, spacing: AppSpacing.s8) {
                        Text("Bon retour parmi nous")
                            .font (AppFont.title1)
                            .foregroundStyle(AppColor.textPrimary)
                        Text("Connectez-vous pour retrouver vos repas, vos activités et vos objectifs sur tous vos appareils.")
                            .font (AppFont.body)
                            .foregroundStyle (AppColor.textSecondary)
                    }
                    
                    if let message = viewModel.messageErreur {
                        AlertBanner(titre: "Connexion impossible", message: message, variante: .error)
                    }
                    
                    VStack (spacing: AppSpacing.s16) {
                        FormField(libelle: "Email",
                                  placeholder: "prenom@exemple.com",
                                  texte: $viewModel.email,
                                  messageErreur: viewModel.erreurEmail,
                                  typeClavier: .emailAddress,
                                  majuscules: .never)
        
                        FormField(libelle: "Mot de passe", placeholder: "Votre mot de passe", texte: $viewModel.motDePasse, messageErreur: viewModel.erreurMotDePasse,
                                  estSecurise: true, majuscules: .never)
                    }
                    
                    AppButton(titre: "Connexion", estActif: viewModel.boutonActif) {
                        Task {await viewModel.seConnecter(session: session)}
                    }
                }
                .padding(AppSpacing.s24)
            }
            .background(AppColor.bgApp)
            .safeAreaInset(edge: .bottom) {
                
                HStack {
                    Text("Pas encore de compte ?")
                        .foregroundStyle(AppColor.textSecondary)
                    
                    NavigationLink("Créer un compte") {
                        InscriptionView()
                    }
                    .foregroundStyle(AppColor.textBrand)
                }
                .font(AppFont.subheadSemibold)
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppColor.bgApp)
            }
        }
    }
}

#Preview {
    ConnexionView()
        .environment(SessionStore())
}
