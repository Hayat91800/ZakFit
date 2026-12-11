import Foundation

struct AlimentService: AlimentServiceProtocol {
    private let api: APIClient

    init(api: APIClient = .shared) {
        self.api = api
    }

    func rechercher(_ texte: String) async throws -> [Aliment] {
        try await api.requete("GET", "/aliments", parametres: texte.isEmpty ? [:] : ["recherche": texte])
    }

    func creer(nom: String, calories100g: Double, proteines100g: Double,
               glucides100g: Double, lipides100g: Double) async throws -> Aliment {
        try await api.requete(
            "POST", "/aliments",
            corps: AlimentPayload(nom: nom, calories100g: calories100g, proteines100g: proteines100g,
                                  glucides100g: glucides100g, lipides100g: lipides100g)
        )
    }
}
