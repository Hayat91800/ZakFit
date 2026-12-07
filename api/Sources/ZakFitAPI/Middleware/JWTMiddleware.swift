import Vapor
import JWT

final class JWTMiddleware: Middleware {
    func respond(to request: Request, chainingTo next: any Responder) -> EventLoopFuture<Response> {

        guard let token = request.headers["Authorization"].first?.split(separator: " ").last else {
            return request.eventLoop.future(error: AccessError.failedAuth)
        }
        let signer = JWTSigner.hs256(key: Secrets.jwt)
        let payload: UtilisateurPayload
        do {
            payload = try signer.verify(String(token), as: UtilisateurPayload.self)
        } catch {
            return request.eventLoop.future(error: AccessError.failedAuth)
        }
        request.auth.login(payload)

        return next.respond(to: request)
    }
}
