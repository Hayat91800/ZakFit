import SwiftUI

struct AjouterRepasView: View {
    let jour: Date
    var estPresente: Bool = false

    @Environment(JournalStore.self) private var journal
    @Environment(ObjectifStore.self) private var objectifStore
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: AjouterRepasViewModel

    init(type: TypeRepas = .petitDejeuner, jour: Date = .now, estPresente: Bool = false) {
        self.jour = jour
        self.estPresente = estPresente
        _viewModel = State(initialValue: AjouterRepasViewModel(type: type))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                SegmentedPicker(options: TypeRepas.allCases, selection: $viewModel.type) { type in
                    type == .petitDejeuner ? "Petit-déj." : type.libelle
                }
                bandeauObjectif
                champRecherche
                if let message = viewModel.messageErreur {
                    AlertBanner(titre: "Une erreur est survenue", message: message, variante: .error)
                }
                resultats
                if viewModel.alimentChoisi != nil {
                    quantite
                }
                NavigationLink {
                    CreerAlimentView { aliment in viewModel.ajouterAlimentCree(aliment) }
                } label: {
                    Label("Créer un aliment personnalisé", systemImage: "plus")
                        .font(AppFont.subheadSemibold)
                        .foregroundStyle(AppColor.textBrand)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppSpacing.s8)
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .navigationTitle("Ajouter un repas")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if estPresente {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(AppColor.textBrand)
                }
            }
        }
        .task(id: viewModel.recherche) {
            await viewModel.rechercher()
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Ajouter au \(viewModel.type.libelle.lowercased())", estActif: viewModel.peutAjouter) {
                Task {
                    if await viewModel.ajouter(journal: journal, jour: jour) {
                        toast.afficher("Repas ajouté à votre journée")
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }

    private var bandeauObjectif: some View {
        let objectif = max(objectifStore.caloriesJournalieres, 1)
        let consommees = journal.calories(le: jour)
        let reste = objectif - Int(consommees.rounded())
        return AppCard(style: .brand) {
            VStack(alignment: .leading, spacing: AppSpacing.s8) {
                HStack {
                    Text("Objectif du jour : \(objectif.enMilliers) kcal")
                        .font(AppFont.footnoteSemibold)
                        .foregroundStyle(AppColor.textPrimary)
                    Spacer()
                    NavigationLink {
                        ObjectifsNutritionnelsView()
                    } label: {
                        Text(reste >= 0 ? "reste \(reste.enMilliers) kcal · Modifier ›"
                                        : "dépassé de \((-reste).enMilliers) kcal · Modifier ›")
                            .font(AppFont.footnoteSemibold)
                            .foregroundStyle(AppColor.textBrand)
                    }
                }
                AppProgressBar(valeur: min(consommees / Double(objectif), 1))
            }
        }
    }

    private var champRecherche: some View {
        HStack(spacing: AppSpacing.s8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColor.iconSecondary)
            TextField("Rechercher un aliment", text: $viewModel.recherche)
                .font(AppFont.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if viewModel.chargement {
                ProgressView()
            }
        }
        .padding(.horizontal, AppSpacing.s16)
        .frame(height: 48)
        .background(AppColor.bgMuted, in: RoundedRectangle(cornerRadius: AppRadius.md))
    }

    @ViewBuilder
    private var resultats: some View {
        let texte = viewModel.recherche.trimmingCharacters(in: .whitespaces)
        if viewModel.resultats.isEmpty, !viewModel.chargement, viewModel.messageErreur == nil {
            AlertBanner(titre: "Aliment introuvable",
                        message: texte.isEmpty ? "Aucun aliment disponible pour le moment."
                                               : "« \(texte) » n’est pas dans la base. Créez-le ci-dessous.",
                        variante: .info)
        } else {
            Text(texte.isEmpty ? "Aliments disponibles" : "Résultats dans la base d’aliments")
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(AppColor.textSecondary)
            VStack(spacing: AppSpacing.s8) {
                ForEach(viewModel.resultats.prefix(20)) { aliment in
                    Button {
                        viewModel.alimentChoisi = aliment
                    } label: {
                        AppListItem(
                            icone: "fork.knife",
                            titre: aliment.nom,
                            sousTitre: "Pour 100 g · P \(aliment.proteines100g.enDecimale) g · G \(aliment.glucides100g.enDecimale) g · L \(aliment.lipides100g.enDecimale) g",
                            valeur: "\(Int(aliment.calories100g.rounded()))",
                            unite: "kcal",
                            accent: .teal
                        )
                        .overlay {
                            if viewModel.alimentChoisi?.id == aliment.id {
                                RoundedRectangle(cornerRadius: AppRadius.lg)
                                    .stroke(AppColor.borderFocus, lineWidth: 2)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder
    private var quantite: some View {
        FormField(libelle: "Quantité consommée (g)", placeholder: "Ex. 150",
                  texte: $viewModel.quantite,
                  messageErreur: viewModel.quantiteValide ? nil : "Saisissez une quantité supérieure à 0.",
                  typeClavier: .decimalPad)
        if let ligne = viewModel.ligne {
            ValeursNutritionnellesCard(
                titre: "Valeurs pour \(ligne.quantiteGrammes.enDecimale) g",
                note: "calcul automatique",
                calories: ligne.calories, proteines: ligne.proteines,
                glucides: ligne.glucides, lipides: ligne.lipides
            )
        }
    }
}
