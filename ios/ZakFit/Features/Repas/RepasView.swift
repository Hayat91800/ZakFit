import SwiftUI

struct LigneDuJour: Identifiable, Hashable {
    let repas: Repas
    let ligne: LigneRepas
    var id: String { "\(repas.id)-\(ligne.id)" }
}

struct RepasView: View {
    @Environment(JournalStore.self) private var journal
    @Environment(ObjectifStore.self) private var objectifStore

    @State private var jour = Date.now
    @State private var afficherCalendrier = false
    @State private var typeAjoute: TypeRepas?

    private var repasDuJour: [Repas] { journal.repas(le: jour) }

    private func lignes(de type: TypeRepas) -> [LigneDuJour] {
        repasDuJour
            .filter { $0.type == type }
            .flatMap { repas in repas.lignes.map { LigneDuJour(repas: repas, ligne: $0) } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.s12) {
                    entete
                    EntetePeriode(
                        titre: jour.titreRelatif,
                        sousTitre: jour.titreRelatif == jour.jourComplet ? "" : jour.jourCompletMinuscule,
                        suivantActif: !Calendar.current.isDateInToday(jour),
                        precedent: { jour = jour.ajouter(jours: -1) },
                        suivant: { jour = jour.ajouter(jours: 1) }
                    )
                    carteBilan
                    if repasDuJour.isEmpty {
                        AlertBanner(titre: "Aucun repas ce jour-là",
                                    message: "Ajoutez un repas pour suivre vos calories et vos macros.",
                                    variante: .info)
                    }
                    ForEach(TypeRepas.allCases) { type in
                        section(type)
                    }
                }
                .padding(.horizontal, AppSpacing.s20)
                .padding(.top, AppSpacing.s8)
                .padding(.bottom, AppSpacing.s24)
            }
            .background(AppColor.bgApp)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: LigneDuJour.self) { element in
                DetailRepasView(repas: element.repas, ligne: element.ligne)
            }
            .sheet(item: $typeAjoute) { type in
                NavigationStack {
                    AjouterRepasView(type: type, jour: jour, estPresente: true)
                }
            }
            .sheet(isPresented: $afficherCalendrier) {
                ChoixDateSheet(titre: "Aller à une date", date: $jour)
            }
        }
    }

    private var entete: some View {
        HStack {
            Text("Repas")
                .font(AppFont.titleLarge)
                .foregroundStyle(AppColor.textPrimary)
            Spacer()
            Button { afficherCalendrier = true } label: {
                Image(systemName: "calendar")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppColor.iconPrimary)
                    .frame(width: 40, height: 40)
                    .background(AppColor.bgSurface, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var carteBilan: some View {
        let objectif = max(objectifStore.caloriesJournalieres, 1)
        let consommees = journal.calories(le: jour)
        let progression = consommees / Double(objectif)
        return AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                HStack(alignment: .firstTextBaseline) {
                    Text(Int(consommees.rounded()).enMilliers)
                        .font(AppFont.numberMedium)
                        .foregroundStyle(AppColor.textPrimary)
                    Text("/ \(objectif.enMilliers) kcal")
                        .font(AppFont.subhead)
                        .foregroundStyle(AppColor.textSecondary)
                    Spacer()
                    AppBadge(titre: "\(Int((progression * 100).rounded())) %",
                             variante: progression > 1 ? .warning : .brand)
                }
                AppProgressBar(valeur: min(progression, 1))
                HStack(spacing: AppSpacing.s12) {
                    macro("Protéines", journal.proteines(le: jour), AppColor.dataProtein)
                    macro("Glucides", journal.glucides(le: jour), AppColor.dataCarbs)
                    macro("Lipides", journal.lipides(le: jour), AppColor.dataFat)
                }
                NavigationLink {
                    ObjectifsNutritionnelsView()
                } label: {
                    Text("Objectifs nutritionnels  ›")
                        .font(AppFont.footnoteSemibold)
                        .foregroundStyle(AppColor.textBrand)
                }
            }
        }
    }

    private func macro(_ nom: String, _ grammes: Double, _ couleur: Color) -> some View {
        HStack(spacing: 5) {
            Circle().fill(couleur).frame(width: 7, height: 7)
            Text("\(nom) \(Int(grammes.rounded())) g")
                .font(AppFont.captionSmall)
                .foregroundStyle(AppColor.textSecondary)
        }
    }

    @ViewBuilder
    private func section(_ type: TypeRepas) -> some View {
        let lignes = self.lignes(de: type)
        if lignes.isEmpty {
            HStack {
                Image(systemName: type.icone)
                    .foregroundStyle(AppColor.iconBrand)
                Text(type.libelle)
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(AppColor.textPrimary)
                Spacer()
                Button("Ajouter") { typeAjoute = type }
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(AppColor.textBrand)
            }
            .padding(.horizontal, AppSpacing.s4)
            .padding(.top, AppSpacing.s8)
        } else {
            let total = lignes.reduce(0) { $0 + $1.ligne.calories }
            VStack(spacing: AppSpacing.s8) {
                HStack {
                    Image(systemName: type.icone)
                        .foregroundStyle(AppColor.iconBrand)
                    Text(type.libelle)
                        .font(AppFont.subheadSemibold)
                        .foregroundStyle(AppColor.textPrimary)
                    Spacer()
                    Text("\(Int(total.rounded())) kcal")
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                    Button { typeAjoute = type } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AppColor.textBrand)
                            .frame(width: 26, height: 26)
                            .background(AppColor.bgBrandSubtle, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, AppSpacing.s4)
                .padding(.top, AppSpacing.s8)
                ForEach(lignes) { element in
                    NavigationLink(value: element) {
                        AppListItem(
                            icone: type.icone,
                            titre: element.ligne.aliment.nom,
                            sousTitre: detail(element.ligne),
                            valeur: "\(Int(element.ligne.calories.rounded()))",
                            unite: "kcal",
                            accent: (type == .dejeuner || type == .diner) ? .teal : .brand
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func detail(_ ligne: LigneRepas) -> String {
        "\(Int(ligne.quantiteGrammes.rounded())) g · P \(ligne.proteines.enDecimale) g · G \(ligne.glucides.enDecimale) g · L \(ligne.lipides.enDecimale) g"
    }
}
