import SwiftUI

struct CreerAlimentView: View {
    var onCree: (Aliment) -> Void = { _ in }

    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = CreerAlimentViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                if let message = viewModel.messageErreur {
                    AlertBanner(titre: "Création impossible", message: message, variante: .error)
                }
                FormField(libelle: "Nom de l’aliment", placeholder: "Ex. Houmous maison",
                          texte: $viewModel.nom, messageErreur: viewModel.erreurNom)
                FormField(libelle: "Calories (pour 100 g)", placeholder: "Ex. 230",
                          texte: $viewModel.calories, messageErreur: viewModel.erreurCalories,
                          typeClavier: .decimalPad)
                HStack(alignment: .top, spacing: AppSpacing.s12) {
                    FormField(libelle: "Protéines (g)", placeholder: "0",
                              texte: $viewModel.proteines, messageErreur: viewModel.erreurProteines,
                              typeClavier: .decimalPad)
                    FormField(libelle: "Glucides (g)", placeholder: "0",
                              texte: $viewModel.glucides, messageErreur: viewModel.erreurGlucides,
                              typeClavier: .decimalPad)
                }
                FormField(libelle: "Lipides (g)", placeholder: "0",
                          texte: $viewModel.lipides, messageErreur: viewModel.erreurLipides,
                          typeClavier: .decimalPad)
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .navigationTitle("Nouvel aliment")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Enregistrer l’aliment", estActif: viewModel.boutonActif) {
                Task {
                    if let aliment = await viewModel.enregistrer() {
                        onCree(aliment)
                        toast.afficher("Aliment créé")
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }
}
