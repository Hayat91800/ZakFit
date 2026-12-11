import SwiftUI

struct ObjectifsActiviteView: View {
    @Environment(ObjectifStore.self) private var objectifStore
    @Environment(ToastCenter.self) private var toast
    @Environment(\.dismiss) private var dismiss

    @State private var seances = 3
    @State private var duree = 30
    @State private var caloriesBrulees = 300
    @State private var enCours = false
    @State private var messageErreur: String?

    private var resume: String {
        let minutes = seances * duree
        let heures = minutes / 60
        let reste = minutes % 60
        let total = heures == 0 ? "\(reste) min" : (reste == 0 ? "\(heures) h" : "\(heures) h \(reste) min")
        return "Soit environ \(total) d’activité par semaine (\(seances) séances × \(duree) min)."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                if let messageErreur {
                    AlertBanner(titre: "Enregistrement impossible", message: messageErreur, variante: .error)
                }
                Text("Objectif hebdomadaire")
                    .font(AppFont.footnoteSemibold)
                    .foregroundStyle(AppColor.textSecondary)
                StepperField(libelle: "Séances par semaine", valeur: $seances, unite: "séances", plage: 1...14)
                StepperField(libelle: "Durée d’une séance", valeur: $duree, unite: "min", plage: 5...300, pas: 5)
                Text(resume)
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textTertiary)
                StepperField(libelle: "Calories à brûler par jour", valeur: $caloriesBrulees, unite: "kcal",
                             plage: 0...5000, pas: 50)
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .navigationTitle("Objectifs d’activité")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let objectif = objectifStore.objectif {
                seances = max(objectif.seancesParSemaine ?? 3, 1)
                duree = objectif.dureeSeanceMinutes ?? 30
                caloriesBrulees = objectif.caloriesBruleesJour ?? 300
            }
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(titre: "Enregistrer mes objectifs", estActif: !enCours) {
                Task { await enregistrer() }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.vertical, AppSpacing.s12)
            .background(AppColor.bgApp)
        }
    }

    private func enregistrer() async {
        enCours = true
        messageErreur = nil
        defer { enCours = false }
        let actuel = objectifStore.objectif
        let nouveau = Objectif(
            id: UUID(),
            modeCalcul: actuel?.modeCalcul ?? .personnalise,
            caloriesJournalieres: objectifStore.caloriesJournalieres,
            seancesParSemaine: seances,
            dureeSeanceMinutes: duree,
            caloriesBruleesJour: caloriesBrulees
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
