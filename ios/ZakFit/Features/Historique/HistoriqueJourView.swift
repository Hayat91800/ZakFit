import SwiftUI

struct HistoriqueJourView: View {
    let jour: Date

    @Environment(JournalStore.self) private var journal
    @Environment(ObjectifStore.self) private var objectifStore

    private var repas: [Repas] { journal.repas(le: jour) }
    private var activites: [Activite] { journal.activites(le: jour) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                carteBilan
                if repas.isEmpty && activites.isEmpty {
                    AlertBanner(titre: "Aucune donnée ce jour-là",
                                message: "Aucun repas ni aucune activité n’a été enregistré.",
                                variante: .info)
                }
                if !repas.isEmpty {
                    titreSection("Repas", total: "\(Int(journal.calories(le: jour).rounded()).enMilliers) kcal")
                    ForEach(TypeRepas.allCases) { type in
                        ligneRepas(type)
                    }
                }
                if !activites.isEmpty {
                    titreSection("Activités", total: "\(activites.count) séance\(activites.count > 1 ? "s" : "")")
                    ForEach(activites) { activite in
                        NavigationLink {
                            ActiviteFormulaireView(activite: activite)
                        } label: {
                            AppListItem(
                                icone: activite.type.icone,
                                titre: activite.nom,
                                sousTitre: "\(activite.dureeMinutes) min · \(activite.type.libelle)",
                                valeur: activite.caloriesBrulees.map { "\($0)" } ?? "—",
                                unite: activite.caloriesBrulees == nil ? nil : "kcal",
                                accent: activite.type.accent
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .navigationTitle(jour.jourComplet)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var carteBilan: some View {
        let objectif = max(objectifStore.caloriesJournalieres, 1)
        let consommees = journal.calories(le: jour)
        return AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: AppSpacing.s2) {
                        Text("Consommées")
                            .font(AppFont.footnote)
                            .foregroundStyle(AppColor.textSecondary)
                        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s4) {
                            Text(Int(consommees.rounded()).enMilliers)
                                .font(AppFont.numberMedium)
                                .foregroundStyle(AppColor.textPrimary)
                            Text("/ \(objectif.enMilliers) kcal")
                                .font(AppFont.footnote)
                                .foregroundStyle(AppColor.textSecondary)
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: AppSpacing.s2) {
                        Text("Brûlées")
                            .font(AppFont.footnote)
                            .foregroundStyle(AppColor.textSecondary)
                        Text("\(journal.caloriesBrulees(le: jour).enMilliers) kcal")
                            .font(AppFont.headline)
                            .foregroundStyle(AppColor.textTeal)
                    }
                }
                AppProgressBar(valeur: min(consommees / Double(objectif), 1))
                Text("Protéines \(Int(journal.proteines(le: jour).rounded())) g · Glucides \(Int(journal.glucides(le: jour).rounded())) g · Lipides \(Int(journal.lipides(le: jour).rounded())) g")
                    .font(AppFont.footnote)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
    }

    private func titreSection(_ titre: String, total: String) -> some View {
        HStack {
            Text(titre)
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textPrimary)
            Spacer()
            Text(total)
                .font(AppFont.footnote)
                .foregroundStyle(AppColor.textSecondary)
        }
        .padding(.top, AppSpacing.s8)
    }

    @ViewBuilder
    private func ligneRepas(_ type: TypeRepas) -> some View {
        let duType = repas.filter { $0.type == type }
        if !duType.isEmpty {
            let aliments = duType.flatMap { $0.lignes.map(\.aliment.nom) }
            let calories = duType.reduce(0) { $0 + $1.calories }
            HStack {
                VStack(alignment: .leading, spacing: AppSpacing.s2) {
                    Text(type.libelle)
                        .font(AppFont.subheadSemibold)
                        .foregroundStyle(AppColor.textPrimary)
                    Text(aliments.joined(separator: ", "))
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textTertiary)
                        .lineLimit(1)
                }
                Spacer()
                Text("\(Int(calories.rounded())) kcal")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary)
            }
            .padding(AppSpacing.s12)
            .frame(maxWidth: .infinity)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
        }
    }
}
