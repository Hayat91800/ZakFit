import Foundation

@Observable
final class InscriptionViewModel {
    // Saisie
    var nom = ""
    var prenom = ""
    var email = ""
    var motDePasse = ""
    var confirmation = ""

    // État
    var enCours = false
    var erreurNom: String?
    var erreurPrenom: String?
    var erreurEmail: String?
    var erreurMotDePasse: String?
    var erreurConfirmation: String?
    var messageErreur: String?

    var utilisateurCree: Utilisateur?

    private let service: any AuthServiceProtocol

    init(service: any AuthServiceProtocol = AuthService()) {
        self.service = service
    }

    var boutonActif: Bool {
        !nom.isEmpty && !prenom.isEmpty && !email.isEmpty
        && !motDePasse.isEmpty && !confirmation.isEmpty && !enCours
    }

    func sInscrire() async {
        messageErreur = nil
        erreurNom = nom.trimmingCharacters(in: .whitespaces).isEmpty ? "Saisissez votre nom." : nil
        erreurPrenom = prenom.trimmingCharacters(in: .whitespaces).isEmpty ? "Saisissez votre prénom." : nil
        erreurEmail = Validator.isEmailValide(email) ? nil : "Adresse email invalide."
        erreurMotDePasse = Validator.isPasswordValide(motDePasse)
            ? nil : "8 caractères minimum, avec une majuscule, un chiffre et un caractère spécial."
        erreurConfirmation = confirmation == motDePasse ? nil : "Les deux mots de passe ne correspondent pas."

        guard [erreurNom, erreurPrenom, erreurEmail, erreurMotDePasse, erreurConfirmation]
            .allSatisfy({ $0 == nil }) else { return }

        enCours = true
        defer { enCours = false }

        do {
            utilisateurCree = try await service.inscription(
                prenom: prenom.trimmingCharacters(in: .whitespaces),
                nom: nom.trimmingCharacters(in: .whitespaces),
                email: email.trimmingCharacters(in: .whitespaces),
                motDePasse: motDePasse
            )
        } catch AuthError.emailDejaUtilise {
            // Cette erreur concerne un champ précis : on l'affiche sous l'email.
            erreurEmail = "Cette adresse email est déjà utilisée."
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
