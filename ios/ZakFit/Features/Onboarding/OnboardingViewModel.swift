import Foundation

@Observable
final class OnboardingViewModel {

    static let nombreEtapes = 4

    var etape = 1

    var sexe: Sexe?
    var dateNaissance = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
    var taille = ""
    var poids = ""
    var niveauActivite: NiveauActivite?
    var erreurTaille: String?
    var erreurPoids: String?

    var objectifSante: ObjectifSante?

    var calories = ""
    var seances = "3"
    var duree = "30"
    var erreurCalories: String?
    var erreurSeances: String?
    var erreurDuree: String?

    var preferences: Set<PreferenceAlimentaire> = []
    var cataloguePreferences: [PreferenceAlimentaire] = []

    var enCours = false
    var messageErreur: String?

    private var caloriesSuggerees = 2000
    private let profilService: any ProfilServiceProtocol
    private let objectifService: any ObjectifServiceProtocol
    private let preferenceService: any PreferenceServiceProtocol

    init(profilService: any ProfilServiceProtocol = ProfilService(),
         objectifService: any ObjectifServiceProtocol = ObjectifService(),
         preferenceService: any PreferenceServiceProtocol = PreferenceService()) {
        self.profilService = profilService
        self.objectifService = objectifService
        self.preferenceService = preferenceService
    }

    func chargerCatalogue() async {
        guard cataloguePreferences.isEmpty else { return }
        do {
            cataloguePreferences = try await preferenceService.recuperer()
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    var estDerniereEtape: Bool { etape == Self.nombreEtapes }
    var titreBouton: String { estDerniereEtape ? "Terminer" : "Continuer" }

    var peutContinuer: Bool { etape != 2 || objectifSante != nil }

    var titreEtape: String {
        switch etape {
        case 1: "Parlons de vous"
        case 2: "Quel est votre objectif ?"
        case 3: "Vos objectifs quotidiens"
        default: "Vos préférences alimentaires"
        }
    }

    var sousTitreEtape: String {
        switch etape {
        case 1: "Ces informations nous aident à calculer vos objectifs."
        case 2: "Choisissez ce qui compte le plus pour vous."
        case 3: "Vous pourrez les ajuster à tout moment."
        default: "Nous adapterons les suggestions à votre régime."
        }
    }

    func retour() {
        if etape > 1 { etape -= 1 }
    }

    func continuer(session: SessionStore, objectifStore: ObjectifStore) async {
        guard validerEtapeCourante() else { return }
        await avancer(session: session, objectifStore: objectifStore)
    }

    func passer(session: SessionStore, objectifStore: ObjectifStore) async {
        await avancer(session: session, objectifStore: objectifStore)
    }

    private func avancer(session: SessionStore, objectifStore: ObjectifStore) async {
        if estDerniereEtape {
            await terminer(session: session, objectifStore: objectifStore)
        } else {
            etape += 1
            if etape == 3 { preparerObjectifs() }
        }
    }

    func basculer(_ preference: PreferenceAlimentaire) {
        if preferences.contains(preference) {
            preferences.remove(preference)
        } else {
            preferences.insert(preference)
        }
    }

    func choisirAucunePreference() {
        preferences.removeAll()
    }

    var aucunePreference: Bool { preferences.isEmpty }

    private func validerEtapeCourante() -> Bool {
        switch etape {
        case 1:
            erreurTaille = nil
            erreurPoids = nil
            if !taille.isEmpty, !(100...250).contains(nombre(taille) ?? 0) {
                erreurTaille = "Saisissez une taille entre 100 et 250 cm."
            }
            if !poids.isEmpty, !(30...300).contains(nombre(poids) ?? 0) {
                erreurPoids = "Saisissez un poids entre 30 et 300 kg."
            }
            return erreurTaille == nil && erreurPoids == nil
        case 3:
            erreurCalories = (800...6000).contains(Int(calories) ?? 0) ? nil : "Saisissez une valeur entre 800 et 6 000 kcal."
            erreurSeances = (0...14).contains(Int(seances) ?? -1) ? nil : "Saisissez un nombre entre 0 et 14."
            erreurDuree = (5...300).contains(Int(duree) ?? 0) ? nil : "Saisissez une durée entre 5 et 300 min."
            return erreurCalories == nil && erreurSeances == nil && erreurDuree == nil
        default:
            return true
        }
    }

    private func nombre(_ texte: String) -> Double? {
        Double(texte.replacingOccurrences(of: ",", with: "."))
    }

    private func preparerObjectifs() {
        let age = Calendar.current.dateComponents([.year], from: dateNaissance, to: .now).year
        caloriesSuggerees = CalculateurCalories.caloriesJournalieres(
            sexe: sexe, age: age, tailleCm: nombre(taille), poidsKg: nombre(poids),
            niveau: niveauActivite, objectif: objectifSante
        ) ?? 2000
        calories = String(caloriesSuggerees)
    }

    private func terminer(session: SessionStore, objectifStore: ObjectifStore) async {
        guard var utilisateur = session.utilisateur else { return }

        messageErreur = nil
        enCours = true
        defer { enCours = false }

        utilisateur.sexe = sexe
        utilisateur.dateNaissance = dateNaissance
        utilisateur.taille = nombre(taille)
        utilisateur.poids = nombre(poids)
        utilisateur.niveauActivite = niveauActivite
        utilisateur.objectifSante = objectifSante
        utilisateur.preferences = preferences.sorted { $0.libelle < $1.libelle }

        let caloriesChoisies = Int(calories) ?? caloriesSuggerees
        let objectif = Objectif(
            id: UUID(),
            modeCalcul: caloriesChoisies == caloriesSuggerees ? .automatique : .personnalise,
            caloriesJournalieres: caloriesChoisies,
            seancesParSemaine: Int(seances),
            dureeSeanceMinutes: Int(duree),
            caloriesBruleesJour: nil
        )

        do {
            let profilEnregistre = try await profilService.mettreAJour(utilisateur)
            let objectifEnregistre = try await objectifService.enregistrer(objectif)
            session.utilisateur = profilEnregistre
            objectifStore.ajouter(objectifEnregistre)
            session.onboardingTermine = true      // RootView bascule sur l'application
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
