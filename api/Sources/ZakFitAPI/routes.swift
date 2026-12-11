import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "It works!"
    }

    // register controllers here (with project architecture order)
        // EXAMPLE ->
        // MyController
        // Space
        // MySecondController

    // start here
    try app.register(collection: AuthController())

    try app.register(collection: ProfilController())

    try app.register(collection: CatalogueController())

    try app.register(collection: ObjectifsController())

    try app.register(collection: AlimentsController())

    try app.register(collection: RepasController())

    try app.register(collection: ActivitesController())

    try app.register(collection: NotificationsController())

    try app.register(collection: RappelsController())

    try app.register(collection: StatistiquesController())

    // ——————
}
