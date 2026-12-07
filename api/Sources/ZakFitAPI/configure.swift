import NIOSSL
import Fluent
import FluentMySQLDriver
import Vapor
import Gatekeeper

/// configures your application
func configure(_ app: Application) async throws {
    // uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    // Les tests annulent leurs migrations : ils utilisent une base distincte.
    let databaseName: String
    if app.environment == .testing {
        databaseName = Environment.get("TEST_DATABASE_NAME") ?? "zakfit_tests"
    } else {
        databaseName = Environment.get("DATABASE_NAME") ?? "zakfit"
    }

    app.databases.use(DatabaseConfigurationFactory.mysql(
        hostname: Environment.get("DATABASE_HOST") ?? "localhost",
        port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? 3306,
        username: Environment.get("DATABASE_USERNAME") ?? "root",
        password: Environment.get("DATABASE_PASSWORD") ?? "",
        database: databaseName
    ), as: .mysql)

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    ContentConfiguration.global.use(encoder: encoder, for: .json)
    ContentConfiguration.global.use(decoder: decoder, for: .json)
    ContentConfiguration.global.use(urlDecoder: URLEncodedFormDecoder(configuration: .init(dateDecodingStrategy: .iso8601)))

    // register migrations here (with project architecture order)
        // EXAMPLE ->
        // MyMigration
        // Space
        // MySecondMigration

    // start here
    app.migrations.add(CreateUtilisateur())

    app.migrations.add(CreatePreferenceAlimentaire())

    app.migrations.add(CreateUtilisateurPreference())

    app.migrations.add(CreateObjectif())

    app.migrations.add(CreateTypeActivite())

    app.migrations.add(CreateActivite())

    app.migrations.add(CreateAliment())

    app.migrations.add(CreateRepas())

    app.migrations.add(CreateLigneRepas())

    app.migrations.add(CreateNotification())

    app.migrations.add(CreateRappelParametre())

    app.migrations.add(SeedCatalogues())

    // Exécute les migrations au démarrage (création des tables + seed)
    try await app.autoMigrate()


    // Configuration de CORS
    let corsConfiguration = CORSMiddleware.Configuration(
        // .all autorise toutes les origines a acceder à l'api
        allowedOrigin : .all,
        // Specifie quel methode HTTP sont autorisé pour les requêtes cross-origin
        // OPTIONS: necessaire pour les request preflight
        allowedMethods: [.GET, .POST, .PUT, .PATCH, .DELETE, .OPTIONS],
        // Specifie quel en tête HTTP peuvent être envoye par le client lors de requête cross-origin
        allowedHeaders: [.accept, .authorization, .contentType, .origin],
        // Duree pendant laquelle le resultat d'une requete preflight est mis en cache par le navigateur
        cacheExpiration: 3600 * 24
    )

    // Ajout du middleware CORS à l'application
    // Il doit passer AVANT le ErrorMiddleware : sinon les réponses d'erreur
    // (409, 403…) partent sans en-têtes CORS et le navigateur les bloque.
    let corsMiddleware = CORSMiddleware(configuration: corsConfiguration)
    app.middleware = .init()
    app.middleware.use(corsMiddleware)
    app.middleware.use(ErrorMiddleware.default(environment: app.environment))

    // Gatekeeper: middleware conçu pour limiter le nombre de requête d'un client peut faire sur une periode définie
    app.caches.use(.memory)
    // Limite lue dans RATE_LIMIT (100 par défaut) : on peut l'augmenter en développement pour lancer la collection Postman
    let limiteParMinute = Environment.get("RATE_LIMIT").flatMap(Int.init(_:)) ?? 100
    app.gatekeeper.config = .init(maxRequests: limiteParMinute, per: .minute)
    app.middleware.use(GatekeeperMiddleware())


    // register routes
    try routes(app)
}
