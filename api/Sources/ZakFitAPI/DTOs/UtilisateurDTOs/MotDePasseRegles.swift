import Vapor

enum MotDePasseRegles {

    static func verifier(_ motDePasse: String) throws {
        let aUneMajuscule = motDePasse.contains { $0.isUppercase }
        let aUnChiffre = motDePasse.contains { $0.isNumber }
        let aUnCaractereSpecial = motDePasse.contains { !$0.isLetter && !$0.isNumber }

        guard aUneMajuscule, aUnChiffre, aUnCaractereSpecial else {
            throw Abort(
                .badRequest,
                reason: "Le mot de passe doit contenir au moins une majuscule, un chiffre et un caractère spécial."
            )
        }
    }
}
