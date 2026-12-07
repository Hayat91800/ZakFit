import Fluent

struct SeedCatalogues: AsyncMigration {

    func prepare(on db: any Database) async throws {
        for nom in ["CARDIO", "MUSCULATION", "YOGA", "MARCHE"] {
            try await TypeActivite(nom: nom).save(on: db)
        }
        for libelle in ["Végétarien", "Végan", "Sans gluten", "Sans lactose", "Halal"] {
            try await PreferenceAlimentaire(libelle: libelle).save(on: db)
        }

        let aliments: [(String, Double, Double, Double, Double)] = [
            ("Poulet rôti", 165, 31, 0, 3.6),
            ("Riz basmati cuit", 130, 2.7, 28.9, 0.3),
            ("Banane", 89, 1.1, 22.8, 0.3),
            ("Pomme", 52, 0.3, 13.8, 0.2),
            ("Œuf dur", 155, 12.6, 1.1, 10.6),
            ("Flocons d'avoine", 372, 13.5, 58.7, 7),
            ("Yaourt nature", 59, 3.5, 4.7, 3.3),
            ("Pain complet", 247, 13, 41, 3.4),
            ("Saumon cuit", 206, 22, 0, 12),
            ("Pâtes cuites", 131, 5, 25, 1.1),
            ("Brocoli cuit", 35, 2.4, 7.2, 0.4),
            ("Lentilles cuites", 116, 9, 20, 0.4),
            ("Amandes", 579, 21, 22, 50),
            ("Fromage blanc 0 %", 45, 8, 4, 0.2),
        ]
        for (nom, kcal, proteines, glucides, lipides) in aliments {
            let aliment = Aliment()
            aliment.nom = nom
            aliment.calories100g = kcal
            aliment.proteines100g = proteines
            aliment.glucides100g = glucides
            aliment.lipides100g = lipides
            aliment.estPersonnalise = false
            try await aliment.save(on: db)
        }
    }

    func revert(on db: any Database) async throws {
        try await Aliment.query(on: db).filter(\.$estPersonnalise == false).delete()
        try await PreferenceAlimentaire.query(on: db).delete()
        try await TypeActivite.query(on: db).delete()
    }
}
