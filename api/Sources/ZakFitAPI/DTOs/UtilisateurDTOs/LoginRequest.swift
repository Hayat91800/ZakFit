import Vapor

struct LoginRequest: Content {
    let email: String
    let motDePasse: String
}
