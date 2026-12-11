import SwiftUI

struct DetailRepasView: View {
    let repas: Repas
    let ligne: LigneRepas

    @Environment(JournalStore.self) private var journal
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var type: TypeRepas
    @State private var quantite: String
    @State private var confirmerSuppression = false
    @State private var enCours = false
    @State private var messageErreur: String?

    init(repas: Repas, ligne: LigneRepas) {
        self.repas = repas
        self.ligne = ligne
        _type = State(initialValue: repas.type)
        _quantite = State(initialValue: ligne.quantiteGrammes.enDecimale)
    }

    private var quantiteGrammes: Double? { quantite.enNombre }
    private var quantiteValide: Bool {
        guard let quantiteGrammes else { return false }
        return Validator.isQuantityValide(quantiteGrammes)
    }
    private var ligneModifiee: LigneRepas {
        LigneRepas(id: ligne.id, aliment: ligne.aliment, quantiteGrammes: quantiteGrammes ?? ligne.quantiteGrammes)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                if let messageErreur {
                    AlertBanner(titre: "Une erreur est survenue", message: messageErreur, variante: .error)
                }
                AppListItem(icone: repas.type.icone, titre: ligne.aliment.nom,
                            sousTitre: "\(repas.type.libelle) · \(repas.date.titreRelatif.lowercased())",
                            valeur: "\(Int(ligne.calories.rounded()))", unite: "kcal", accent: .teal)
                SegmentedPicker(options: TypeRepas.allCases, selection: $type) { type in
                    type == .petitDejeuner ? "Petit-déj." : type.libelle
                }
                FormField(libelle: "Quantité consommée (g)", placeholder: "Ex. 150",
                          texte: $quantite,
                          messageErreur: quantiteValide ? nil : "Saisissez une quantité supérieure à 0.",
                          typeClavier: .decimalPad)
                ValeursNutritionnellesCard(
                    titre: "Valeurs nutritionnelles",
                    calories: ligneModifiee.calories, proteines: ligneModifiee.proteines,
                    glucides: ligneModifiee.glucides, lipides: ligneModifiee.lipides
                )
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .navigationTitle("Détail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { confirmerSuppression = true } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(AppColor.iconPrimary)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: AppSpacing.s8) {
                AppButton(titre: "Enregistrer les modifications", estActif: quantiteValide && !enCours) {
                    Task { await enregistrer() }
                }
                AppButton(titre: "Supprimer ce repas", style: .danger, estActif: !enCours) {
                    confirmerSuppression = true
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
        .confirmationDialog("Supprimer ce repas ?", isPresented: $confirmerSuppression, titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) { Task { await supprimer() } }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("« \(ligne.aliment.nom) » sera retiré de votre journée. Cette action est définitive.")
        }
    }

    private func lignesRestantes() -> [LigneRepas] {
        repas.lignes.filter { $0.id != ligne.id }
    }

    private func enregistrer() async {
        guard quantiteValide else { return }
        enCours = true
        messageErreur = nil
        defer { enCours = false }
        let nouveau = Repas(id: UUID(), type: type, date: repas.date, lignes: lignesRestantes() + [ligneModifiee])
        do {
            try await journal.remplacer(repas, par: nouveau)
            toast.afficher("Repas modifié")
            dismiss()
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    private func supprimer() async {
        enCours = true
        messageErreur = nil
        defer { enCours = false }
        let restantes = lignesRestantes()
        let nouveau = restantes.isEmpty ? nil : Repas(id: UUID(), type: repas.type, date: repas.date, lignes: restantes)
        do {
            try await journal.remplacer(repas, par: nouveau)
            toast.afficher("Repas supprimé")
            dismiss()
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
