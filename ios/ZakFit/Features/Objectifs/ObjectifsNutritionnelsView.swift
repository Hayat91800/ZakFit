import SwiftUI

struct ObjectifsNutritionnelsView: View {
    @Environment(SessionStore.self) private var session
    @Environment(ObjectifStore.self) private var objectifStore
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var mode: ModeCalcul = .automatique
    @State private var caloriesPerso = 2000
    @State private var enCours = false
    @State private var messageErreur: String?

    private var caloriesAuto: Int? {
        guard let u = session.utilisateur else { return nil }
        return CalculateurCalories.caloriesJournalieres(
            sexe: u.sexe, age: u.age, tailleCm: u.taille, poidsKg: u.poids,
            niveau: u.niveauActivite, objectif: u.objectifSante
        )
    }

    private var resumeProfil: String {
        guard let u = session.utilisateur else { return "" }
        var parties: [String] = []
        if let sexe = u.sexe { parties.append(sexe.libelle) }
        if let age = u.age { parties.append("\(age) ans") }
        if let taille = u.taille { parties.append("\(taille.enDecimale) cm") }
        if let poids = u.poids { parties.append("\(poids.enDecimale) kg") }
        if let niveau = u.niveauActivite { parties.append(niveau.libelle) }
        return parties.joined(separator: " · ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                SegmentedPicker(options: ModeCalcul.allCases, selection: $mode) { $0.libelle }
                if let messageErreur {
                    AlertBanner(titre: "Enregistrement impossible", message: messageErreur, variante: .error)
                }
                if mode == .automatique {
                    automatique
                } else {
                    personnalise
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .navigationTitle("Objectifs nutritionnels")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            mode = objectifStore.objectif?.modeCalcul ?? .automatique
            caloriesPerso = objectifStore.objectif?.caloriesJournalieres ?? caloriesAuto ?? 2000
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Enregistrer mes objectifs", estActif: peutEnregistrer && !enCours) {
                Task { await enregistrer() }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }

    private var peutEnregistrer: Bool {
        mode == .personnalise || caloriesAuto != nil
    }

    @ViewBuilder
    private var automatique: some View {
        if let caloriesAuto {
            AppCard(style: .brand) {
                VStack(alignment: .leading, spacing: AppSpacing.s8) {
                    Text("Objectif calorique quotidien")
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                    HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s4) {
                        Text(caloriesAuto.enMilliers)
                            .font(AppFont.numberLarge)
                            .foregroundStyle(AppColor.textBrand)
                        Text("kcal / jour")
                            .font(AppFont.subhead)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                    Text("Calculé d’après votre sexe, votre âge, votre taille, votre poids et votre niveau d’activité.")
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                    Text(resumeProfil)
                        .font(AppFont.footnoteSemibold)
                        .foregroundStyle(AppColor.textPrimary)
                    NavigationLink {
                        ModifierProfilView()
                    } label: {
                        Text("Modifier mes informations  ›")
                            .font(AppFont.footnoteSemibold)
                            .foregroundStyle(AppColor.textBrand)
                    }
                }
            }
        } else {
            AlertBanner(titre: "Profil incomplet",
                        message: "Renseignez votre sexe, votre date de naissance, votre taille, votre poids et votre niveau d’activité pour calculer l’objectif automatiquement.",
                        variante: .warning)
            NavigationLink {
                ModifierProfilView()
            } label: {
                Text("Compléter mon profil  ›")
                    .font(AppFont.footnoteSemibold)
                    .foregroundStyle(AppColor.textBrand)
            }
        }
    }

    private var personnalise: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            StepperField(libelle: "Calories par jour", valeur: $caloriesPerso, unite: "kcal",
                         plage: 800...6000, pas: 50)
            Text("Choisissez l’objectif calorique qui vous convient : il remplace le calcul automatique.")
                .font(AppFont.footnote)
                .foregroundStyle(AppColor.textTertiary)
        }
    }

    private func enregistrer() async {
        enCours = true
        messageErreur = nil
        defer { enCours = false }
        let actuel = objectifStore.objectif
        let nouveau = Objectif(
            id: UUID(),
            modeCalcul: mode,
            caloriesJournalieres: mode == .automatique ? (caloriesAuto ?? caloriesPerso) : caloriesPerso,
            seancesParSemaine: actuel?.seancesParSemaine,
            dureeSeanceMinutes: actuel?.dureeSeanceMinutes,
            caloriesBruleesJour: actuel?.caloriesBruleesJour
        )
        do {
            try await objectifStore.enregistrer(nouveau)
            toast.afficher("Objectifs enregistrés")
            dismiss()
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
