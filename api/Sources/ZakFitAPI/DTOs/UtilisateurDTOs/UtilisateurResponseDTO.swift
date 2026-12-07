import Vapor
import Fluent

struct UtilisateurResponseDTO: Content {
    var id: UUID
    var prenom: String
    var nom: String
    var email: String
    var taille: Double?
    var poids: Double?
    var sexe: Sexe?
    var dateNaissance: Date?
    var niveauActivite: NiveauActivite?
    var objectifSante: ObjectifSante?
    var dateInscription: Date
    var preferences: [PreferenceResponseDTO]
}

extension Utilisateur {
    func toDTO() throws -> UtilisateurResponseDTO {
        return UtilisateurResponseDTO(
            id: try requireID(),
            prenom: prenom,
            nom: nom,
            email: email,
            taille: taille,
            poids: poids,
            sexe: sexe,
            dateNaissance: dateNaissance,
            niveauActivite: niveauActivite,
            objectifSante: objectifSante,
            dateInscription: dateInscription,
            preferences: try ($preferences.value ?? []).map { try $0.toDTO() }
        )
    }
}
