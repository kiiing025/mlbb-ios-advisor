import XCTest
@testable import MLBBAdvisorApp

final class ItemBuildEngineTests: XCTestCase {
    func testMarksmanBuildAddsAntiHealIntoEstes() {
        let engine = ItemBuildEngine(items: StarterCatalog.items)
        let build = engine.build(
            for: StarterCatalog.heroes.first { $0.id == "bruno" }!,
            enemyHeroes: StarterCatalog.heroes.filter { $0.id == "estes" },
            threats: [.sustainHeal]
        )

        XCTAssertTrue(build.items.contains { $0.item.id == "sea-halberd" })
        XCTAssertEqual(build.spell, "Flicker")
        XCTAssertEqual(build.emblem, "Marksman: Agility, Weapon Master, Quantum Charge")
    }

    func testTankBuildPrioritizesAthenaAgainstMagicBurst() {
        let engine = ItemBuildEngine(items: StarterCatalog.items)
        let build = engine.build(
            for: StarterCatalog.heroes.first { $0.id == "tigreal" }!,
            enemyHeroes: StarterCatalog.heroes.filter { $0.id == "gord" },
            threats: [.magicBurst, .heavyCC]
        )

        XCTAssertTrue(build.items.contains { $0.item.id == "athenas-shield" })
        XCTAssertTrue(build.items.contains { $0.item.id == "tough-boots" })
        XCTAssertEqual(build.spell, "Flicker")
    }
}
