import Foundation
import Vapor
import JWT

struct UtilisateurPayload: JWTPayload, Authenticatable {
    var id: UUID
    var expiration: Date

    func verify(using signer: JWTSigner) throws {
        if self.expiration < Date() {
            throw JWTError.invalidJWK // Lancer une erreur si le token est expiré
        }
    }

    init(id: UUID) {
        self.id = id
        self.expiration = Date().addingTimeInterval(3600 * 72)
    }
}
