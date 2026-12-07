import Fluent
import Vapor

final class Objectif: Model, @unchecked Sendable {
    static let schema = "objectif"

    @ID(custom: "id_objectif", generatedBy: .random) var id: UUID?
    @Parent(key: "id_utilisateur") var utilisateur: Utilisateur
    // Date de création : sert à retrouver l'objectif courant (le plus récent)
    @Timestamp(key: "date_creation", on: .create) var dateCreation: Date?
    @Field(key: "mode_calcul_calories") var modeCalcul: ModeCalcul
    @Field(key: "calories_journalieres") var caloriesJournalieres: Int
    @OptionalField(key: "seances_par_semaine") var seancesParSemaine: Int?
    @OptionalField(key: "duree_seance_minutes") var dureeSeanceMinutes: Int?
    @OptionalField(key: "calories_brulees_jour") var caloriesBruleesJour: Int?

    init() {}
}
