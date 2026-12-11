import Foundation

@Observable
final class CreerAlimentViewModel {
    var nom = ""
    var calories = ""
    var proteines = ""
    var glucides = ""
    var lipides = ""

    var erreurNom: String?
    var erreurCalories: String?
    var erreurProteines: String?
    var erreurGlucides: String?
    var erreurLipides: String?
    var messageErreur: String?
    var enCours = false

    private let service: any AlimentServiceProtocol

    init(service: any AlimentServiceProtocol = AlimentService()) {
        self.service = service
    }

    var boutonActif: Bool { !nom.isEmpty && !calories.isEmpty && !enCours }

    private func valeur(_ texte: String) -> Double? {
        texte.isEmpty ? 0 : texte.enNombre.flatMap { $0 >= 0 ? $0 : nil }
    }

    func enregistrer() async -> Aliment? {
        messageErreur = nil
        erreurNom = nom.trimmingCharacters(in: .whitespaces).isEmpty ? "Saisissez le nom de l’aliment." : nil
        erreurCalories = valeur(calories) == nil ? "Saisissez un nombre positif." : nil
        erreurProteines = valeur(proteines) == nil ? "Saisissez un nombre positif." : nil
        erreurGlucides = valeur(glucides) == nil ? "Saisissez un nombre positif." : nil
        erreurLipides = valeur(lipides) == nil ? "Saisissez un nombre positif." : nil
        guard erreurNom == nil, erreurCalories == nil, erreurProteines == nil,
              erreurGlucides == nil, erreurLipides == nil,
              let kcal = valeur(calories), let p = valeur(proteines),
              let g = valeur(glucides), let l = valeur(lipides) else { return nil }
        enCours = true
        defer { enCours = false }
        do {
            return try await service.creer(nom: nom.trimmingCharacters(in: .whitespaces),
                                           calories100g: kcal, proteines100g: p,
                                           glucides100g: g, lipides100g: l)
        } catch {
            messageErreur = error.localizedDescription
            return nil
        }
    }
}
