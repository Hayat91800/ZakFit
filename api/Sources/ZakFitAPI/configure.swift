import NIOSSL
import Fluent
import FluentMySQLDriver
import FluentSQLiteDriver
import Vapor
import Gatekeeper

func configure(_ app: Application) async throws {

    if app.environment == .testing {
        app.databases.use(.sqlite(.memory), as: .sqlite)
    } else {
        app.databases.use(DatabaseConfigurationFactory.mysql(
            hostname: Environment.get("DATABASE_HOST") ?? "localhost",
            port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? 3306,
            username: Environment.get("DATABASE_USERNAME") ?? "root",
            password: Environment.get("DATABASE_PASSWORD") ?? "",
            database: Environment.get("DATABASE_NAME") ?? "zakfit"
        ), as: .mysql)
    }

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    ContentConfiguration.global.use(encoder: encoder, for: .json)
    ContentConfiguration.global.use(decoder: decoder, for: .json)
    ContentConfiguration.global.use(urlDecoder: URLEncodedFormDecoder(configuration: .init(dateDecodingStrategy: .iso8601)))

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

    try await app.autoMigrate()

    let corsConfiguration = CORSMiddleware.Configuration(
        allowedOrigin : .all,
        allowedMethods: [.GET, .POST, .PUT, .PATCH, .DELETE, .OPTIONS],
        allowedHeaders: [.accept, .authorization, .contentType, .origin],
        cacheExpiration: 3600 * 24
    )

    let corsMiddleware = CORSMiddleware(configuration: corsConfiguration)
    app.middleware = .init()
    app.middleware.use(corsMiddleware)
    app.middleware.use(ErrorMiddleware.default(environment: app.environment))

    app.caches.use(.memory)
    let limiteParMinute = Environment.get("RATE_LIMIT").flatMap(Int.init(_:)) ?? 100
    app.gatekeeper.config = .init(maxRequests: limiteParMinute, per: .minute)
    app.middleware.use(GatekeeperMiddleware())

    try routes(app)
}
