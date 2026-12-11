import SwiftUI

struct ModifierProfilView: View {
    @Environment(SessionStore.self) private var session
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var prenom = ""
    @State private var nom = ""
    @State private var sexe: Sexe?
    @State private var dateNaissance = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
    @State private var taille = ""
    @State private var poids = ""
    @State private var niveau: NiveauActivite?
    @State private var charge = false

    @State private var erreurPrenom: String?
    @State private var erreurNom: String?
    @State private var erreurTaille: String?
    @State private var erreurPoids: String?
    @State private var messageErreur: String?
    @State private var enCours = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                if let messageErreur {
                    AlertBanner(titre: "Enregistrement impossible", message: messageErreur, variante: .error)
                }
                FormField(libelle: "Prénom", placeholder: "Camille", texte: $prenom,
                          messageErreur: erreurPrenom, majuscules: .words)
                FormField(libelle: "Nom", placeholder: "Durand", texte: $nom,
                          messageErreur: erreurNom, majuscules: .words)
                SelectField(libelle: "Sexe", placeholder: "Choisir", options: Sexe.allCases,
                            selection: $sexe, libelleOption: { $0.libelle })
                DateField(libelle: "Date de naissance", date: $dateNaissance)
                FormField(libelle: "Taille (cm)", placeholder: "Ex. 168", texte: $taille,
                          messageErreur: erreurTaille, typeClavier: .decimalPad)
                FormField(libelle: "Poids (kg)", placeholder: "Ex. 64", texte: $poids,
                          messageErreur: erreurPoids, typeClavier: .decimalPad)
                SelectField(libelle: "Niveau d’activité", placeholder: "Choisir", options: NiveauActivite.allCases,
                            selection: $niveau, libelleOption: { $0.libelle })
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.bgApp)
        .navigationTitle("Modifier le profil")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: remplir)
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Enregistrer", estActif: !enCours && !prenom.isEmpty && !nom.isEmpty) {
                Task { await enregistrer() }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }

    private func remplir() {
        guard !charge, let u = session.utilisateur else { return }
        charge = true
        prenom = u.prenom
        nom = u.nom
        sexe = u.sexe
        if let naissance = u.dateNaissance { dateNaissance = naissance }
        taille = u.taille?.enDecimale ?? ""
        poids = u.poids?.enDecimale ?? ""
        niveau = u.niveauActivite
    }

    private func enregistrer() async {
        guard var u = session.utilisateur else { return }
        messageErreur = nil
        erreurPrenom = prenom.trimmingCharacters(in: .whitespaces).isEmpty ? "Saisissez votre prénom." : nil
        erreurNom = nom.trimmingCharacters(in: .whitespaces).isEmpty ? "Saisissez votre nom." : nil
        erreurTaille = taille.isEmpty || (100...250).contains(taille.enNombre ?? 0) ? nil : "Saisissez une taille entre 100 et 250 cm."
        erreurPoids = poids.isEmpty || (30...300).contains(poids.enNombre ?? 0) ? nil : "Saisissez un poids entre 30 et 300 kg."
        guard erreurPrenom == nil, erreurNom == nil, erreurTaille == nil, erreurPoids == nil else { return }

        u.prenom = prenom.trimmingCharacters(in: .whitespaces)
        u.nom = nom.trimmingCharacters(in: .whitespaces)
        u.sexe = sexe
        u.dateNaissance = dateNaissance
        u.taille = taille.enNombre
        u.poids = poids.enNombre
        u.niveauActivite = niveau

        enCours = true
        defer { enCours = false }
        do {
            try await session.mettreAJour(u)
            toast.afficher("Profil mis à jour")
            dismiss()
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
