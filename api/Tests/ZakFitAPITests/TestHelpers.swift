@testable import ZakFitAPI
import Fluent
import JWT
import XCTVapor

let secretDeTest = "secret-de-test"
let motDePasseValide = "Zakfit2026!"

// Comme dans le cours : en mode .testing, configure utilise une base SQLite en mémoire.
// Chaque test crée donc sa propre application, avec une base neuve et vide,
// qui disparaît quand l'application est fermée : aucun nettoyage à faire.
func withApp(_ test: (Application) async throws -> Void) async throws {
    setenv("JWT_SECRET", secretDeTest, 1)
    setenv("RATE_LIMIT", "100000", 1)

    let app = try await Application.make(.testing)
    do {
        try await configure(app)
        try await test(app)
    } catch {
        try? await app.asyncShutdown()
        throw error
    }
    try await app.asyncShutdown()
}

struct ErrorBody: Content {
    var error: Bool
    var reason: String
}

private func preparer(_ req: inout XCTHTTPRequest, token: String?) {
    if let token {
        req.headers.bearerAuthorization = BearerAuthorization(token: token)
    }
    req.headers.replaceOrAdd(name: "X-Forwarded-For", value: "127.0.0.1")
}

func envoyer(
    _ app: Application,
    _ methode: HTTPMethod,
    _ chemin: String,
    token: String? = nil,
    afterResponse: (XCTHTTPResponse) async throws -> Void
) async throws {
    try await app.test(methode, chemin, beforeRequest: { req in
        preparer(&req, token: token)
    }, afterResponse: afterResponse)
}

func envoyer<Body: Content>(
    _ app: Application,
    _ methode: HTTPMethod,
    _ chemin: String,
    token: String? = nil,
    body: Body,
    afterResponse: (XCTHTTPResponse) async throws -> Void
) async throws {
    try await app.test(methode, chemin, beforeRequest: { req in
        preparer(&req, token: token)
        try req.content.encode(body)
    }, afterResponse: afterResponse)
}

func raison(_ res: XCTHTTPResponse) throws -> String {
    try res.content.decode(ErrorBody.self).reason
}

func dateISO(_ texte: String) -> Date {
    ISO8601DateFormatter().date(from: texte)!
}

struct InscriptionBody: Content {
    var prenom: String
    var nom: String
    var email: String
    var motDePasse: String
}

struct ProfilBody: Content {
    var prenom: String?
    var nom: String?
    var email: String?
    var taille: Double?
    var poids: Double?
    var sexe: String?
    var dateNaissance: Date?
    var niveauActivite: String?
    var objectifSante: String?
    var preferenceIDs: [UUID]?
}

struct ObjectifBody: Content {
    var modeCalcul: String?
    var caloriesJournalieres: Int?
    var seancesParSemaine: Int?
    var dureeSeanceMinutes: Int?
    var caloriesBruleesJour: Int?
}

struct RepasBody: Content {
    var type: String?
    var date: Date?
    var lignes: [CreateLigneRepasDTO]?
}

struct ActiviteBody: Content {
    var type: String?
    var nom: String?
    var dureeMinutes: Int?
    var caloriesBrulees: Int?
    var date: Date?
}

struct Compte {
    let token: String
    let utilisateur: UtilisateurResponseDTO
}

@discardableResult
func inscrire(
    _ app: Application,
    prenom: String = "Camille",
    nom: String = "Durand",
    email: String = "camille@example.com",
    motDePasse: String = motDePasseValide
) async throws -> Compte {
    var compte: Compte?
    try await envoyer(
        app, .POST, "auth/inscription",
        body: InscriptionBody(prenom: prenom, nom: nom, email: email, motDePasse: motDePasse)
    ) { res in
        XCTAssertEqual(res.status, .ok)
        let reponse = try res.content.decode(AuthResponseDTO.self)
        compte = Compte(token: reponse.token, utilisateur: reponse.utilisateur)
    }
    return try XCTUnwrap(compte)
}

func alimentCommun(_ app: Application, token: String, recherche: String) async throws -> AlimentResponseDTO {
    var aliment: AlimentResponseDTO?
    try await envoyer(app, .GET, "aliments?recherche=\(recherche)", token: token) { res in
        aliment = try res.content.decode([AlimentResponseDTO].self).first
    }
    return try XCTUnwrap(aliment)
}

@discardableResult
func creerAlimentPerso(
    _ app: Application,
    token: String,
    nom: String = "Granola maison",
    calories: Double = 450
) async throws -> AlimentResponseDTO {
    var aliment: AlimentResponseDTO?
    try await envoyer(
        app, .POST, "aliments", token: token,
        body: CreateAlimentDTO(
            nom: nom, calories100g: calories, proteines100g: 10, glucides100g: 60, lipides100g: 15
        )
    ) { res in
        XCTAssertEqual(res.status, .ok)
        aliment = try res.content.decode(AlimentResponseDTO.self)
    }
    return try XCTUnwrap(aliment)
}

@discardableResult
func creerRepas(
    _ app: Application,
    token: String,
    type: TypeRepas = .dejeuner,
    date: Date = dateISO("2026-12-01T12:00:00Z"),
    lignes: [(aliment: AlimentResponseDTO, grammes: Double)]
) async throws -> RepasResponseDTO {
    var repas: RepasResponseDTO?
    let corps = CreateRepasDTO(
        type: type,
        date: date,
        lignes: lignes.map { CreateLigneRepasDTO(alimentID: $0.aliment.id, quantiteGrammes: $0.grammes) }
    )
    try await envoyer(app, .POST, "repas", token: token, body: corps) { res in
        XCTAssertEqual(res.status, .ok)
        repas = try res.content.decode(RepasResponseDTO.self)
    }
    return try XCTUnwrap(repas)
}

@discardableResult
func creerActivite(
    _ app: Application,
    token: String,
    type: String = "CARDIO",
    nom: String = "Course",
    dureeMinutes: Int = 30,
    caloriesBrulees: Int? = 300,
    date: Date = dateISO("2026-12-01T12:00:00Z")
) async throws -> ActiviteResponseDTO {
    var activite: ActiviteResponseDTO?
    let corps = CreateActiviteDTO(
        type: type, nom: nom, dureeMinutes: dureeMinutes, caloriesBrulees: caloriesBrulees, date: date
    )
    try await envoyer(app, .POST, "activites", token: token, body: corps) { res in
        XCTAssertEqual(res.status, .ok)
        activite = try res.content.decode(ActiviteResponseDTO.self)
    }
    return try XCTUnwrap(activite)
}
