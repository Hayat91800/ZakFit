import Fluent
import Vapor

final class PreferenceAlimentaire: Model, @unchecked Sendable {
    static let schema = "preference_alimentaire"

    @ID(custom: "id_preference", generatedBy: .random) var id: UUID?
    @Field(key: "libelle_preference") var libelle: String

    init() {}
    init(libelle: String) { self.libelle = libelle }
}

final class UtilisateurPreference: Model, @unchecked Sendable {
    static let schema = "utilisateur_preference"

    final class IDs: Fields, Hashable, @unchecked Sendable {
        @Parent(key: "id_utilisateur") var utilisateur: Utilisateur
        @Parent(key: "id_preference") var preference: PreferenceAlimentaire

        init() {}
        init(utilisateurID: UUID, preferenceID: UUID) {
            $utilisateur.id = utilisateurID
            $preference.id = preferenceID
        }
        static func == (l: IDs, r: IDs) -> Bool {
            l.$utilisateur.id == r.$utilisateur.id && l.$preference.id == r.$preference.id
        }
        func hash(into h: inout Hasher) {
            h.combine($utilisateur.id)
            h.combine($preference.id)
        }
    }

    @CompositeID var id: IDs?

    var utilisateur: Utilisateur { id!.utilisateur }
    var preference: PreferenceAlimentaire { id!.preference }


    init() {}
    init(utilisateurID: UUID, preferenceID: UUID) {
        self.id = IDs(utilisateurID: utilisateurID, preferenceID: preferenceID)
    }
}
