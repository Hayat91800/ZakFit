import Vapor

struct AuthResponseDTO: Content {
    var token: String
    var utilisateur: UtilisateurResponseDTO
}
