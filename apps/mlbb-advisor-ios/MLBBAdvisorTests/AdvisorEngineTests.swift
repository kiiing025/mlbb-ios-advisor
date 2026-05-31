import XCTest
@testable import MLBBAdvisorApp

final class AdvisorEngineTests: XCTestCase {
    func testGoldLaneRecommendsLaneFitWithTwoAlternatives() {
        let engine = AdvisorEngine(heroes: StarterCatalog.heroes, items: StarterCatalog.items)
        let result = engine.recommend(
            state: DraftState(
                lane: .gold,
                chosenHeroId: nil,
                allyHeroIds: [],
                enemyHeroIds: ["hanabi", "miya"],
                enemyItemIds: [],
                threatTags: [.lateGameScaling]
            )
        )

        XCTAssertEqual(result.lane, .gold)
        XCTAssertEqual(result.bestPick.hero.lanes.contains(.gold), true)
        XCTAssertEqual(result.alternatives.count, 2)
        XCTAssertFalse(result.bestPick.reason.isEmpty)
        XCTAssertEqual(result.build.items.count, 6)
    }

    func testRoamIntoTigrealAtlasSuggestsDiggie() {
        let engine = AdvisorEngine(heroes: StarterCatalog.heroes, items: StarterCatalog.items)
        let result = engine.recommend(
            state: DraftState(
                lane: .roam,
                chosenHeroId: nil,
                allyHeroIds: [],
                enemyHeroIds: ["tigreal", "atlas"],
                enemyItemIds: [],
                threatTags: [.heavyCC]
            )
        )

        XCTAssertEqual(result.bestPick.hero.id, "diggie")
        XCTAssertTrue(result.bestPick.reason.contains("counters"))
    }
}
