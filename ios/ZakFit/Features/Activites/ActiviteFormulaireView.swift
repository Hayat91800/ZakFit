import SwiftUI

// Ajouter une activité
struct ActiviteFormulaireView: View {
    var estPresente: Bool = false

    @Environment(JournalStore.self) private var journal
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: ActiviteFormulaireViewModel
    @State private var confirmerSuppression = false

    init(activite: Activite? = nil, estPresente: Bool = false) {
        self.estPresente = estPresente
        _viewModel = State(initialValue: ActiviteFormulaireViewModel(activite: activite))
    }

    private let colonnes = [GridItem(.flexible(), spacing: AppSpacing.s12), GridItem(.flexible(), spacing: AppSpacing.s12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                if let message = viewModel.messageErreur {
                    AlertBanner(titre: "Enregistrement impossible", message: message, variante: .error)
                }
                Text("Type d’activité")
                    .font(AppFont.footnoteSemibold)
                    .foregroundStyle(AppColor.textSecondary)
                LazyVGrid(columns: colonnes, spacing: AppSpacing.s12) {
                    ForEach(TypeActivite.allCases) { type in
                        carteType(type)
                    }
                }
                FormField(libelle: "Nom de l’activité", placeholder: "Ex. Course à pied",
                          texte: $viewModel.nom,
                          messageAide: "Précisez l’activité : course à pied, vélo, natation…",
                          messageErreur: viewModel.erreurNom,
                          majuscules: .sentences)
                FormField(libelle: "Durée (minutes)", placeholder: "Ex. 30",
                          texte: $viewModel.duree, messageErreur: viewModel.erreurDuree,
                          typeClavier: .numberPad)
                FormField(libelle: "Calories brûlées (facultatif)", placeholder: "Ex. 320",
                          texte: $viewModel.calories, messageErreur: viewModel.erreurCalories,
                          typeClavier: .numberPad)
                DateField(libelle: "Date", date: $viewModel.date)
                if viewModel.estModification {
                    AppButton(titre: "Supprimer cette activité", style: .danger, estActif: !viewModel.enCours) {
                        confirmerSuppression = true
                    }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .navigationTitle(viewModel.estModification ? "Détail" : "Ajouter une activité")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if estPresente {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(AppColor.textBrand)
                }
            }
            if viewModel.estModification {
                ToolbarItem(placement: .primaryAction) {
                    Button { confirmerSuppression = true } label: {
                        Image(systemName: "trash").foregroundStyle(AppColor.iconPrimary)
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: viewModel.estModification ? "Enregistrer les modifications" : "Enregistrer l’activité",
                      estActif: viewModel.boutonActif) {
                Task {
                    let modification = viewModel.estModification
                    if await viewModel.enregistrer(journal: journal) {
                        toast.afficher(modification ? "Activité modifiée" : "Activité ajoutée")
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
        .confirmationDialog("Supprimer cette activité ?", isPresented: $confirmerSuppression, titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) {
                Task {
                    if await viewModel.supprimer(journal: journal) {
                        toast.afficher("Activité supprimée")
                        dismiss()
                    }
                }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Cette action est définitive.")
        }
    }

    private func carteType(_ type: TypeActivite) -> some View {
        let estSelectionne = viewModel.type == type
        return Button { viewModel.type = type } label: {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                Image(systemName: type.icone)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(estSelectionne ? AppColor.iconOnBrand : AppColor.iconSecondary)
                    .frame(width: 36, height: 36)
                    .background(estSelectionne ? AppColor.bgBrand : AppColor.bgMuted, in: Circle())
                Text(type.libelle)
                    .font(estSelectionne ? AppFont.subheadSemibold : AppFont.bodyMedium)
                    .foregroundStyle(estSelectionne ? AppColor.textBrand : AppColor.textPrimary)
            }
            .padding(AppSpacing.s12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(estSelectionne ? AppColor.bgBrandSubtle : AppColor.bgSurface,
                        in: RoundedRectangle(cornerRadius: AppRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(estSelectionne ? AppColor.borderFocus : AppColor.borderDefault, lineWidth: estSelectionne ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
