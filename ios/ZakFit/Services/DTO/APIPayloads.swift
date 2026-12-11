import Foundation

struct ConnexionPayload: Encodable {
    let email: String
    let motDePasse: String
}

struct InscriptionPayload: Encodable {
    let prenom: String
    let nom: String
    let email: String
    let motDePasse: String
}

struct AuthReponse: Decodable {
    let token: String
    let utilisateur: Utilisateur
}

struct ProfilPayload: Encodable {
    let prenom: String
    let nom: String
    let email: String
    let taille: Double?
    let poids: Double?
    let sexe: Sexe?
    let dateNaissance: Date?
    let niveauActivite: NiveauActivite?
    let objectifSante: ObjectifSante?
    let preferenceIDs: [UUID]

    init(_ utilisateur: Utilisateur) {
        prenom = utilisateur.prenom
        nom = utilisateur.nom
        email = utilisateur.email
        taille = utilisateur.taille
        poids = utilisateur.poids
        sexe = utilisateur.sexe
        dateNaissance = utilisateur.dateNaissance
        niveauActivite = utilisateur.niveauActivite
        objectifSante = utilisateur.objectifSante
        preferenceIDs = utilisateur.preferences.map(\.id)
    }
}

struct ObjectifPayload: Encodable {
    let modeCalcul: ModeCalcul
    let caloriesJournalieres: Int
    let seancesParSemaine: Int?
    let dureeSeanceMinutes: Int?
    let caloriesBruleesJour: Int?

    init(_ objectif: Objectif) {
        modeCalcul = objectif.modeCalcul
        caloriesJournalieres = objectif.caloriesJournalieres
        seancesParSemaine = (objectif.seancesParSemaine ?? 0) > 0 ? objectif.seancesParSemaine : nil
        dureeSeanceMinutes = objectif.dureeSeanceMinutes
        caloriesBruleesJour = objectif.caloriesBruleesJour
    }
}

struct LigneRepasPayload: Encodable {
    let alimentID: UUID
    let quantiteGrammes: Double
}

struct RepasPayload: Encodable {
    let type: TypeRepas
    let date: Date
    let lignes: [LigneRepasPayload]

    init(_ repas: Repas) {
        type = repas.type
        date = repas.date
        lignes = repas.lignes.map { LigneRepasPayload(alimentID: $0.aliment.id, quantiteGrammes: $0.quantiteGrammes) }
    }
}

struct LigneRepasReponse: Decodable {
    let aliment: Aliment
    let quantiteGrammes: Double
}

struct RepasReponse: Decodable {
    let id: UUID
    let type: TypeRepas
    let date: Date
    let lignes: [LigneRepasReponse]

    func versRepas() -> Repas {
        Repas(
            id: id, type: type, date: date,
            lignes: lignes.map { LigneRepas(id: $0.aliment.id, aliment: $0.aliment, quantiteGrammes: $0.quantiteGrammes) }
        )
    }
}

struct ActivitePayload: Encodable {
    let type: String
    let nom: String
    let dureeMinutes: Int
    let caloriesBrulees: Int?
    let date: Date

    init(_ activite: Activite) {
        type = activite.type.rawValue
        nom = activite.nom
        dureeMinutes = activite.dureeMinutes
        caloriesBrulees = activite.caloriesBrulees
        date = activite.date
    }
}
