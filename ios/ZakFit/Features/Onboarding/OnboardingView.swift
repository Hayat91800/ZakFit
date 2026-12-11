import SwiftUI

struct OnboardingView: View {
    @Environment(SessionStore.self) private var session
    @Environment(ObjectifStore.self) private var objectifStore
    @State private var viewModel = OnboardingViewModel()

    var body: some View {
        VStack(spacing: AppSpacing.s16) {
            entete
            progression

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s16) {
                    titre
                    contenu
                }
                .padding(.bottom, AppSpacing.s8)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)

            pied
        }
        .padding(.horizontal, AppSpacing.s20)
        .background(AppColor.bgApp)
        .animation(.easeInOut(duration: 0.2), value: viewModel.etape)
        .task { await viewModel.chargerCatalogue() }
    }

    private var entete: some View {
        HStack {
            if viewModel.etape > 1 {
                Button {
                    viewModel.retour()
                } label: {
                    Label("Retour", systemImage: "chevron.left")
                        .font(AppFont.subheadSemibold)
                        .foregroundStyle(AppColor.textBrand)
                }
            }
            Spacer()
            Text("Étape \(viewModel.etape) sur \(OnboardingViewModel.nombreEtapes)")
                .font(AppFont.subhead)
                .foregroundStyle(AppColor.textTertiary)
        }
        .frame(height: 44)
    }

    private var progression: some View {
        HStack(spacing: 6) {
            ForEach(1...OnboardingViewModel.nombreEtapes, id: \.self) { numero in
                Capsule()
                    .fill(numero <= viewModel.etape ? AppColor.bgBrand : AppColor.bgMuted)
                    .frame(height: 4)
            }
        }
    }

    private var titre: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(viewModel.titreEtape)
                .font(AppFont.title2)
                .foregroundStyle(AppColor.textPrimary)
            Text(viewModel.sousTitreEtape)
                .font(AppFont.subhead)
                .foregroundStyle(AppColor.textSecondary)
        }
    }

    @ViewBuilder
    private var contenu: some View {
        switch viewModel.etape {
        case 1: etapeProfil
        case 2: etapeObjectif
        case 3: etapeObjectifsQuotidiens
        default: etapePreferences
        }
    }

    private var etapeProfil: some View {
        VStack(spacing: AppSpacing.s12) {
            SelectField(libelle: "Sexe", placeholder: "Sélectionner",
                        options: Sexe.allCases, selection: $viewModel.sexe,
                        libelleOption: { $0.libelle })
            DateField(libelle: "Date de naissance", date: $viewModel.dateNaissance)
            FormField(libelle: "Taille (cm)", placeholder: "168",
                      texte: $viewModel.taille,
                      messageErreur: viewModel.erreurTaille,
                      typeClavier: .decimalPad)
            FormField(libelle: "Poids (kg)", placeholder: "64",
                      texte: $viewModel.poids,
                      messageErreur: viewModel.erreurPoids,
                      typeClavier: .decimalPad)
            SelectField(libelle: "Niveau d’activité", placeholder: "Sélectionner",
                        options: NiveauActivite.allCases, selection: $viewModel.niveauActivite,
                        libelleOption: { $0.libelle },
                        messageAide: "Sert à calculer votre objectif calorique quotidien.")
        }
    }

    private var etapeObjectif: some View {
        carte {
            ForEach(ObjectifSante.allCases) { objectif in
                SelectableRow(titre: objectif.libelle, sousTitre: objectif.description,
                              estSelectionne: viewModel.objectifSante == objectif) {
                    viewModel.objectifSante = objectif
                }
                if objectif != ObjectifSante.allCases.last {
                    Divider().padding(.leading, AppSpacing.s16)
                }
            }
        }
    }

    private var etapeObjectifsQuotidiens: some View {
        VStack(spacing: AppSpacing.s12) {
            FormField(libelle: "Objectif calorique (kcal / jour)", placeholder: "2000",
                      texte: $viewModel.calories,
                      messageAide: "Calculé automatiquement selon votre profil. Modifiable.",
                      messageErreur: viewModel.erreurCalories,
                      typeClavier: .numberPad)
            FormField(libelle: "Séances par semaine", placeholder: "3",
                      texte: $viewModel.seances,
                      messageErreur: viewModel.erreurSeances,
                      typeClavier: .numberPad)
            FormField(libelle: "Durée par séance (min)", placeholder: "30",
                      texte: $viewModel.duree,
                      messageErreur: viewModel.erreurDuree,
                      typeClavier: .numberPad)
        }
    }

    private var etapePreferences: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            Text("Régimes et exclusions")
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(AppColor.textSecondary)

            carte {
                ForEach(viewModel.cataloguePreferences) { preference in
                    SelectableRow(titre: preference.libelle,
                                  estSelectionne: viewModel.preferences.contains(preference)) {
                        viewModel.basculer(preference)
                    }
                    Divider().padding(.leading, AppSpacing.s16)
                }
                SelectableRow(titre: "Aucune préférence",
                              estSelectionne: viewModel.aucunePreference) {
                    viewModel.choisirAucunePreference()
                }
            }
        }
    }

    private func carte<Contenu: View>(@ViewBuilder _ contenu: () -> Contenu) -> some View {
        VStack(spacing: 0, content: contenu)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    private var pied: some View {
        VStack(spacing: AppSpacing.s8) {
            if let message = viewModel.messageErreur {
                AlertBanner(titre: "Enregistrement impossible", message: message, variante: .error)
            }
            AppButton(titre: viewModel.titreBouton,
                      estActif: viewModel.peutContinuer && !viewModel.enCours) {
                Task { await viewModel.continuer(session: session, objectifStore: objectifStore) }
            }
            AppButton(titre: "Passer cette étape", style: .ghost, estActif: !viewModel.enCours) {
                Task { await viewModel.passer(session: session, objectifStore: objectifStore) }
            }
        }
        .padding(.bottom, AppSpacing.s8)
    }
}

#Preview {
    let session = SessionStore()
    session.ouvrirSession(.camille, onboardingTermine: false)
    return OnboardingView()
        .environment(session)
        .environment(ObjectifStore())
}
