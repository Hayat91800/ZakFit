import SwiftUI

struct ModifierChampProfilSheet: View {
    let champ: ChampProfil

    @Environment(SessionStore.self) private var session
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var brouillon: Utilisateur?
    @State private var dateNaissance = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
    @State private var taille = ""
    @State private var poids = ""
    @State private var catalogue: [PreferenceAlimentaire] = []
    @State private var messageErreur: String?
    @State private var enCours = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                Text(champ.titre)
                    .font(AppFont.title3)
                    .foregroundStyle(AppColor.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, AppSpacing.s20)
                if let messageErreur {
                    AlertBanner(titre: "Enregistrement impossible", message: messageErreur, variante: .error)
                }
                contenu
                AppButton(titre: "Enregistrer", estActif: !enCours) {
                    Task { await enregistrer() }
                }
                AppButton(titre: "Annuler", style: .secondary) { dismiss() }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .presentationDetents([.medium, .large])
        .onAppear(perform: preparer)
        .task {
            if champ == .preferences, catalogue.isEmpty {
                do {
                    catalogue = try await PreferenceService().recuperer()
                } catch {
                    messageErreur = error.localizedDescription
                }
            }
        }
    }

    @ViewBuilder
    private var contenu: some View {
        switch champ {
        case .sexe:
            liste {
                ForEach(Sexe.allCases) { sexe in
                    SelectableRow(titre: sexe.libelle, estSelectionne: brouillon?.sexe == sexe) {
                        brouillon?.sexe = sexe
                    }
                    if sexe != Sexe.allCases.last { Divider() }
                }
            }
        case .age:
            DateField(libelle: "Date de naissance", date: $dateNaissance)
        case .taille:
            FormField(libelle: "Taille (cm)", placeholder: "Ex. 168", texte: $taille, typeClavier: .decimalPad)
        case .poids:
            FormField(libelle: "Poids (kg)", placeholder: "Ex. 64", texte: $poids, typeClavier: .decimalPad)
        case .niveau:
            liste {
                ForEach(NiveauActivite.allCases) { niveau in
                    SelectableRow(titre: niveau.libelle, sousTitre: niveau.description,
                                  estSelectionne: brouillon?.niveauActivite == niveau) {
                        brouillon?.niveauActivite = niveau
                    }
                    if niveau != NiveauActivite.allCases.last { Divider() }
                }
            }
        case .objectif:
            liste {
                ForEach(ObjectifSante.allCases) { objectif in
                    SelectableRow(titre: objectif.libelle, sousTitre: objectif.description,
                                  estSelectionne: brouillon?.objectifSante == objectif) {
                        brouillon?.objectifSante = objectif
                    }
                    if objectif != ObjectifSante.allCases.last { Divider() }
                }
            }
        case .preferences:
            liste {
                ForEach(catalogue) { preference in
                    SelectableRow(titre: preference.libelle,
                                  estSelectionne: brouillon?.preferences.contains(preference) == true) {
                        basculer(preference)
                    }
                    Divider()
                }
                SelectableRow(titre: "Aucune préférence",
                              estSelectionne: brouillon?.preferences.isEmpty == true) {
                    brouillon?.preferences = []
                }
            }
        }
    }

    private func liste<Contenu: View>(@ViewBuilder contenu: () -> Contenu) -> some View {
        VStack(spacing: 0) {
            contenu()
        }
        .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    private func preparer() {
        guard brouillon == nil, let utilisateur = session.utilisateur else { return }
        brouillon = utilisateur
        if let naissance = utilisateur.dateNaissance { dateNaissance = naissance }
        taille = utilisateur.taille?.enDecimale ?? ""
        poids = utilisateur.poids?.enDecimale ?? ""
    }

    private func basculer(_ preference: PreferenceAlimentaire) {
        guard var preferences = brouillon?.preferences else { return }
        if let index = preferences.firstIndex(of: preference) {
            preferences.remove(at: index)
        } else {
            preferences.append(preference)
        }
        brouillon?.preferences = preferences
    }

    private func enregistrer() async {
        guard var utilisateur = brouillon else { return }
        messageErreur = nil
        switch champ {
        case .age:
            utilisateur.dateNaissance = dateNaissance
        case .taille:
            guard let valeur = taille.enNombre, (100...250).contains(valeur) else {
                messageErreur = "Saisissez une taille entre 100 et 250 cm."
                return
            }
            utilisateur.taille = valeur
        case .poids:
            guard let valeur = poids.enNombre, (30...300).contains(valeur) else {
                messageErreur = "Saisissez un poids entre 30 et 300 kg."
                return
            }
            utilisateur.poids = valeur
        default:
            break
        }
        enCours = true
        defer { enCours = false }
        do {
            try await session.mettreAJour(utilisateur)
            toast.afficher("Profil mis à jour")
            dismiss()
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
