import Foundation

// construit chaque requête HTTP (méthode, URL, JSON), ajoute le token dans l'en-tête Authorization, envoie, lit la réponse, convertit les dates ISO 8601 et traduit les codes d'erreur.

struct APIClient {
    static let shared = APIClient()

    private let encodeur: JSONEncoder
    private let decodeur: JSONDecoder

    init() {
        let encodeur = JSONEncoder()
        encodeur.dateEncodingStrategy = .iso8601
        self.encodeur = encodeur

        let decodeur = JSONDecoder()
        decodeur.dateDecodingStrategy = .custom { decoder in
            let texte = try decoder.singleValueContainer().decode(String.self)
            let format = ISO8601DateFormatter()
            format.formatOptions = [.withInternetDateTime]
            if let date = format.date(from: texte) { return date }
            format.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = format.date(from: texte) { return date }
            throw DecodingError.dataCorrupted(
                .init(codingPath: decoder.codingPath, debugDescription: "Date illisible : \(texte)")
            )
        }
        self.decodeur = decodeur
    }

    static func texte(_ date: Date) -> String {
        let format = ISO8601DateFormatter()
        format.formatOptions = [.withInternetDateTime]
        return format.string(from: date)
    }

    func requete<Reponse: Decodable>(
        _ methode: String,
        _ chemin: String,
        parametres: [String: String] = [:],
        corps: (any Encodable)? = nil,
        authentifie: Bool = true
    ) async throws -> Reponse {
        let donnees = try await envoyer(methode, chemin, parametres: parametres, corps: corps, authentifie: authentifie)
        do {
            return try decodeur.decode(Reponse.self, from: donnees)
        } catch {
            print("Décodage impossible pour \(chemin) : \(error)")
            throw APIError.reponseInvalide
        }
    }

    func requeteSansReponse(
        _ methode: String,
        _ chemin: String,
        parametres: [String: String] = [:],
        corps: (any Encodable)? = nil,
        authentifie: Bool = true
    ) async throws {
        _ = try await envoyer(methode, chemin, parametres: parametres, corps: corps, authentifie: authentifie)
    }

    private func envoyer(
        _ methode: String,
        _ chemin: String,
        parametres: [String: String],
        corps: (any Encodable)?,
        authentifie: Bool
    ) async throws -> Data {
        var composants = URLComponents(url: APIConfig.baseURL.appending(path: chemin), resolvingAgainstBaseURL: false)
        if !parametres.isEmpty {
            composants?.queryItems = parametres.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = composants?.url else { throw APIError.reponseInvalide }

        var requete = URLRequest(url: url)
        requete.httpMethod = methode
        requete.setValue("application/json", forHTTPHeaderField: "Accept")

        if let corps {
            requete.setValue("application/json", forHTTPHeaderField: "Content-Type")
            requete.httpBody = try encodeur.encode(corps)
        }
        if authentifie, let token = TokenStore.lire() {
            requete.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let donnees: Data
        let reponse: URLResponse
        do {
            (donnees, reponse) = try await URLSession.shared.data(for: requete)
        } catch {
            print("Réseau indisponible pour \(chemin) : \(error)")
            throw APIError.reseauIndisponible
        }

        guard let http = reponse as? HTTPURLResponse else { throw APIError.reponseInvalide }

        switch http.statusCode {
        case 200..<300:
            return donnees
        case 401 where authentifie:
            TokenStore.supprimer()
            throw APIError.sessionExpiree
        default:
            throw APIError.serveur(statut: http.statusCode, message: message(depuis: donnees))
        }
    }

    private func message(depuis donnees: Data) -> String {
        struct ErreurServeur: Decodable { let reason: String }
        return (try? JSONDecoder().decode(ErreurServeur.self, from: donnees))?.reason
            ?? "Une erreur est survenue."
    }
}
