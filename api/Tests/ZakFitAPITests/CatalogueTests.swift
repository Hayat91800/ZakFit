@testable import ZakFitAPI
import XCTVapor

final class CatalogueTests: XCTestCase {

    func testListPreferencesReturnsSeededCatalogue() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "preferences", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                let libelles = try res.content.decode([PreferenceResponseDTO].self).map(\.libelle)
                XCTAssertEqual(libelles.count, 5)
                XCTAssertTrue(libelles.contains("Halal"))
                XCTAssertTrue(libelles.contains("Végétarien"))
            }
        }
    }

    func testListActivityTypesReturnsFourTypesSortedByName() async throws {
        try await withApp { app in
            let compte = try await inscrire(app)

            try await envoyer(app, .GET, "types-activite", token: compte.token) { res in
                XCTAssertEqual(res.status, .ok)
                let noms = try res.content.decode([TypeActiviteResponseDTO].self).map(\.nom)
                XCTAssertEqual(noms, ["CARDIO", "MARCHE", "MUSCULATION", "YOGA"])
            }
        }
    }
}
