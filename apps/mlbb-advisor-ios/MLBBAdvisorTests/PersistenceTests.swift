import XCTest
@testable import MLBBAdvisorApp

final class PersistenceTests: XCTestCase {
    func testSavedCompRoundTripsThroughJSON() throws {
        let comp = SavedComp(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "Heavy CC",
            enemyHeroIds: ["tigreal", "atlas"],
            threatTags: [.heavyCC, .physicalBurst]
        )

        let data = try JSONEncoder().encode(comp)
        let decoded = try JSONDecoder().decode(SavedComp.self, from: data)

        XCTAssertEqual(decoded.name, "Heavy CC")
        XCTAssertEqual(decoded.enemyHeroIds, ["tigreal", "atlas"])
        XCTAssertEqual(decoded.threatTags, [.heavyCC, .physicalBurst])
    }

    func testAppStoreCanApplySavedComp() {
        let store = AppStore()
        let comp = SavedComp(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "Anti engage",
            enemyHeroIds: ["tigreal", "atlas"],
            threatTags: [.heavyCC]
        )

        store.apply(comp)

        XCTAssertEqual(store.draft.enemyHeroIds, ["tigreal", "atlas"])
        XCTAssertEqual(store.draft.threatTags, [.heavyCC])
    }
}
