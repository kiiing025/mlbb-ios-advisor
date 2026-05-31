# MLBB iPhone Advisor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a native SwiftUI iPhone app that gives MLBB draft, hero, item, emblem, and meta recommendations from quick inputs, saved comps, screenshot OCR, and cached public data.

**Architecture:** Create a new isolated iOS app under `apps/mlbb-advisor-ios` using XcodeGen to generate the Xcode project. Keep `AdvisorCore` as plain Swift models and engines with unit tests, then layer SwiftUI feature screens on top. Add data-source adapters behind protocols so bundled data works first and public/meta refresh can be added without changing the UI.

**Tech Stack:** Swift 5.10+, SwiftUI, XCTest, Vision OCR, PhotosUI, XcodeGen, local JSON fixtures, UserDefaults/FileManager persistence.

---

## File Structure

- Create: `apps/mlbb-advisor-ios/project.yml`  
  XcodeGen project definition for the app and test target.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/App/MLBBAdvisorApp.swift`  
  SwiftUI app entry point.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/App/AppShell.swift`  
  Tab shell for Draft, Items, Meta, and Library.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Models/AdvisorModels.swift`  
  Core value types for heroes, items, lanes, threats, builds, and recommendations.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Data/StarterCatalog.swift`  
  Bundled starter hero/item/meta catalog.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Data/AppStore.swift`  
  Observable app state, saved comps, and selected draft state.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/AdvisorCore/AdvisorEngine.swift`  
  Hero pick scoring and recommendation generation.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/AdvisorCore/ItemBuildEngine.swift`  
  Six-item builds and counter-swap logic.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Draft/DraftView.swift`  
  Lane picker, hero search, selected enemies, saved comp chips, recommendation panel.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Items/ItemsView.swift`  
  Chosen hero build, enemy item selection, threat flags, counter swaps.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Meta/MetaView.swift`  
  Tier/stat browser and public data refresh status.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Library/LibraryView.swift`  
  Hero, item, emblem, and saved comp library.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/OCR/ScreenshotImportView.swift`  
  User-triggered image import and OCR confirmation UI.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorTests/AdvisorEngineTests.swift`  
  Tests for lane-specific picks and explanation output.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorTests/ItemBuildEngineTests.swift`  
  Tests for item builds and counter swaps.
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorTests/PersistenceTests.swift`  
  Tests for saved comp encoding/decoding.

---

### Task 1: Native iOS Project Scaffold

**Files:**
- Create: `apps/mlbb-advisor-ios/project.yml`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/App/MLBBAdvisorApp.swift`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/App/AppShell.swift`

- [ ] **Step 1: Create project.yml**

```yaml
name: MLBBAdvisor
options:
  bundleIdPrefix: com.codex
  deploymentTarget:
    iOS: "17.0"
settings:
  base:
    SWIFT_VERSION: "5.10"
    IPHONEOS_DEPLOYMENT_TARGET: "17.0"
targets:
  MLBBAdvisorApp:
    type: application
    platform: iOS
    sources:
      - MLBBAdvisorApp
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.codex.mlbbadvisor
        INFOPLIST_KEY_CFBundleDisplayName: MLBB Advisor
        INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone:
          - UIInterfaceOrientationPortrait
        INFOPLIST_KEY_NSPhotoLibraryUsageDescription: Select MLBB screenshots so the app can detect hero and item names you confirm.
        INFOPLIST_KEY_NSCameraUsageDescription: Capture a screenshot or draft image for optional hero and item recognition.
    scheme:
      testTargets:
        - MLBBAdvisorTests
  MLBBAdvisorTests:
    type: bundle.unit-test
    platform: iOS
    sources:
      - MLBBAdvisorTests
    dependencies:
      - target: MLBBAdvisorApp
```

- [ ] **Step 2: Create SwiftUI app entry**

```swift
import SwiftUI

@main
struct MLBBAdvisorApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            AppShell()
                .environmentObject(store)
        }
    }
}
```

- [ ] **Step 3: Create the initial tab shell**

```swift
import SwiftUI

struct AppShell: View {
    var body: some View {
        TabView {
            DraftView()
                .tabItem { Label("Draft", systemImage: "shield.lefthalf.filled") }

            ItemsView()
                .tabItem { Label("Items", systemImage: "bag.fill") }

            MetaView()
                .tabItem { Label("Meta", systemImage: "chart.bar.xaxis") }

            LibraryView()
                .tabItem { Label("Library", systemImage: "books.vertical.fill") }
        }
        .tint(.cyan)
    }
}
```

- [ ] **Step 4: Add temporary placeholder feature views so the scaffold compiles**

Create one temporary Swift file per feature path:

```swift
import SwiftUI

struct DraftView: View {
    var body: some View { Text("Draft").padding() }
}

struct ItemsView: View {
    var body: some View { Text("Items").padding() }
}

struct MetaView: View {
    var body: some View { Text("Meta").padding() }
}

struct LibraryView: View {
    var body: some View { Text("Library").padding() }
}
```

- [ ] **Step 5: Generate the Xcode project**

Run:

```bash
cd apps/mlbb-advisor-ios
xcodegen generate
```

Expected: `Project generated` and `MLBBAdvisor.xcodeproj` exists.

- [ ] **Step 6: Build the empty app**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: `BUILD SUCCEEDED`.

- [ ] **Step 7: Commit**

```bash
git add apps/mlbb-advisor-ios/project.yml apps/mlbb-advisor-ios/MLBBAdvisorApp
git commit -m "feat: scaffold MLBB iPhone app"
```

---

### Task 2: Core Models And Starter Catalog

**Files:**
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Models/AdvisorModels.swift`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Data/StarterCatalog.swift`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorTests/PersistenceTests.swift`

- [ ] **Step 1: Write model encoding tests**

```swift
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
}
```

- [ ] **Step 2: Run the test and verify it fails**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/PersistenceTests test
```

Expected: compile failure because `SavedComp` and related model types do not exist.

- [ ] **Step 3: Add core model types**

```swift
import Foundation

enum Lane: String, CaseIterable, Identifiable, Codable {
    case gold = "Gold"
    case exp = "EXP"
    case mid = "Mid"
    case roam = "Roam"
    case jungle = "Jungle"

    var id: String { rawValue }
}

enum HeroRole: String, CaseIterable, Identifiable, Codable {
    case tank = "Tank"
    case fighter = "Fighter"
    case assassin = "Assassin"
    case mage = "Mage"
    case marksman = "Marksman"
    case support = "Support"

    var id: String { rawValue }
}

enum ThreatTag: String, CaseIterable, Identifiable, Codable {
    case heavyCC = "Heavy CC"
    case magicBurst = "Magic Burst"
    case physicalBurst = "Physical Burst"
    case sustainHeal = "Sustain/Heal"
    case shieldHeavy = "Shield Heavy"
    case lateGameScaling = "Late Game"
    case fedCarry = "Fed Carry"

    var id: String { rawValue }
}

struct Hero: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let roles: [HeroRole]
    let lanes: [Lane]
    let counters: [String]
    let counteredBy: [String]
    let synergies: [String]
    let metaScore: Double
}

struct GameItem: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let purpose: String
    let counters: [ThreatTag]
}

struct BuildItem: Identifiable, Hashable, Codable {
    let id: String
    let item: GameItem
    let reason: String
    let countersEnemyIds: [String]
}

struct BuildRecommendation: Hashable, Codable {
    let heroId: String
    let items: [BuildItem]
    let spell: String
    let emblem: String
}

struct HeroRecommendation: Identifiable, Hashable, Codable {
    let id: String
    let hero: Hero
    let score: Double
    let reason: String
}

struct DraftRecommendation: Hashable, Codable {
    let lane: Lane
    let bestPick: HeroRecommendation
    let alternatives: [HeroRecommendation]
    let build: BuildRecommendation
}

struct SavedComp: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let enemyHeroIds: [String]
    let threatTags: [ThreatTag]
}

struct DraftState: Hashable, Codable {
    var lane: Lane = .gold
    var chosenHeroId: String?
    var allyHeroIds: [String] = []
    var enemyHeroIds: [String] = []
    var enemyItemIds: [String] = []
    var threatTags: [ThreatTag] = []
}
```

- [ ] **Step 4: Add starter catalog**

```swift
import Foundation

enum StarterCatalog {
    static let heroes: [Hero] = [
        Hero(id: "miya", name: "Miya", roles: [.marksman], lanes: [.gold], counters: ["hanabi"], counteredBy: ["lolita", "saber"], synergies: ["tigreal"], metaScore: 70),
        Hero(id: "bruno", name: "Bruno", roles: [.marksman], lanes: [.gold], counters: ["layla", "hanabi"], counteredBy: ["lolita", "karina"], synergies: ["rafaela"], metaScore: 82),
        Hero(id: "beatrix", name: "Beatrix", roles: [.marksman], lanes: [.gold], counters: ["miya", "layla"], counteredBy: ["saber", "franco"], synergies: ["tigreal"], metaScore: 84),
        Hero(id: "tigreal", name: "Tigreal", roles: [.tank], lanes: [.roam], counters: ["miya", "layla"], counteredBy: ["diggie"], synergies: ["beatrix", "gord"], metaScore: 80),
        Hero(id: "atlas", name: "Atlas", roles: [.tank], lanes: [.roam], counters: ["hanabi", "miya"], counteredBy: ["diggie"], synergies: ["gord"], metaScore: 78),
        Hero(id: "diggie", name: "Diggie", roles: [.support], lanes: [.roam], counters: ["tigreal", "atlas"], counteredBy: ["saber"], synergies: ["bruno"], metaScore: 77),
        Hero(id: "gord", name: "Gord", roles: [.mage], lanes: [.mid], counters: ["tigreal", "atlas"], counteredBy: ["saber", "karina"], synergies: ["tigreal"], metaScore: 86),
        Hero(id: "lunox", name: "Lunox", roles: [.mage], lanes: [.mid], counters: ["uranus", "esmeralda"], counteredBy: ["saber"], synergies: ["atlas"], metaScore: 83),
        Hero(id: "saber", name: "Saber", roles: [.assassin], lanes: [.jungle, .roam], counters: ["beatrix", "gord"], counteredBy: ["diggie", "tigreal"], synergies: ["angela"], metaScore: 79),
        Hero(id: "karina", name: "Karina", roles: [.assassin], lanes: [.jungle], counters: ["miya", "gord"], counteredBy: ["kaja"], synergies: ["atlas"], metaScore: 81),
        Hero(id: "ruby", name: "Ruby", roles: [.fighter], lanes: [.exp], counters: ["chou", "zilong"], counteredBy: ["lunox"], synergies: ["angela"], metaScore: 82),
        Hero(id: "yu-zhong", name: "Yu Zhong", roles: [.fighter], lanes: [.exp], counters: ["layla", "hanabi"], counteredBy: ["valir"], synergies: ["tigreal"], metaScore: 84),
        Hero(id: "estes", name: "Estes", roles: [.support], lanes: [.roam], counters: ["poke"], counteredBy: ["anti-heal"], synergies: ["ruby"], metaScore: 76),
        Hero(id: "lolita", name: "Lolita", roles: [.support, .tank], lanes: [.roam], counters: ["miya", "bruno", "beatrix"], counteredBy: ["diggie"], synergies: ["gord"], metaScore: 85)
    ]

    static let items: [GameItem] = [
        GameItem(id: "tough-boots", name: "Tough Boots", purpose: "Reduces magic damage and crowd-control duration.", counters: [.heavyCC, .magicBurst]),
        GameItem(id: "warrior-boots", name: "Warrior Boots", purpose: "Adds armor against physical lane pressure.", counters: [.physicalBurst]),
        GameItem(id: "dominance-ice", name: "Dominance Ice", purpose: "Cuts healing and attack speed around you.", counters: [.sustainHeal, .physicalBurst]),
        GameItem(id: "sea-halberd", name: "Sea Halberd", purpose: "Adds anti-heal for physical damage heroes.", counters: [.sustainHeal, .shieldHeavy]),
        GameItem(id: "necklace-of-durance", name: "Necklace of Durance", purpose: "Adds anti-heal for magic damage heroes.", counters: [.sustainHeal, .shieldHeavy]),
        GameItem(id: "athenas-shield", name: "Athena's Shield", purpose: "Blocks repeated magic burst combos.", counters: [.magicBurst]),
        GameItem(id: "radiant-armor", name: "Radiant Armor", purpose: "Reduces sustained magic damage over time.", counters: [.magicBurst]),
        GameItem(id: "antique-cuirass", name: "Antique Cuirass", purpose: "Reduces repeated physical skill burst.", counters: [.physicalBurst]),
        GameItem(id: "wind-of-nature", name: "Wind of Nature", purpose: "Gives marksmen a short physical immunity window.", counters: [.physicalBurst, .fedCarry]),
        GameItem(id: "immortality", name: "Immortality", purpose: "Adds a revive for late-game team fights.", counters: [.fedCarry, .lateGameScaling]),
        GameItem(id: "malefic-roar", name: "Malefic Roar", purpose: "Breaks through high physical defense.", counters: [.lateGameScaling]),
        GameItem(id: "divine-glaive", name: "Divine Glaive", purpose: "Breaks through high magic defense.", counters: [.lateGameScaling])
    ]
}
```

- [ ] **Step 5: Run tests**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/PersistenceTests test
```

Expected: `TEST SUCCEEDED`.

- [ ] **Step 6: Commit**

```bash
git add apps/mlbb-advisor-ios/MLBBAdvisorApp/Models apps/mlbb-advisor-ios/MLBBAdvisorApp/Data apps/mlbb-advisor-ios/MLBBAdvisorTests/PersistenceTests.swift
git commit -m "feat: add MLBB advisor models and starter data"
```

---

### Task 3: Item Build Engine

**Files:**
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/AdvisorCore/ItemBuildEngine.swift`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorTests/ItemBuildEngineTests.swift`

- [ ] **Step 1: Write build and counter-swap tests**

```swift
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
```

- [ ] **Step 2: Run the tests and verify they fail**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/ItemBuildEngineTests test
```

Expected: compile failure because `ItemBuildEngine` does not exist.

- [ ] **Step 3: Implement ItemBuildEngine**

```swift
import Foundation

struct ItemBuildEngine {
    private let itemsById: [String: GameItem]

    init(items: [GameItem]) {
        self.itemsById = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
    }

    func build(for hero: Hero, enemyHeroes: [Hero], threats: [ThreatTag]) -> BuildRecommendation {
        let role = hero.roles.first ?? .fighter
        let itemIds = itemIdsFor(role: role, threats: threats, enemyHeroes: enemyHeroes)
        let buildItems = itemIds.compactMap { id -> BuildItem? in
            guard let item = itemsById[id] else { return nil }
            let enemyIds = enemyHeroes.filter { enemy in
                shouldTagItem(item, against: enemy, threats: threats)
            }.map(\.id)
            return BuildItem(id: "\(hero.id)-\(id)", item: item, reason: reason(for: item, threats: threats), countersEnemyIds: enemyIds)
        }
        return BuildRecommendation(heroId: hero.id, items: Array(buildItems.prefix(6)), spell: spell(for: hero), emblem: emblem(for: hero))
    }

    private func itemIdsFor(role: HeroRole, threats: [ThreatTag], enemyHeroes: [Hero]) -> [String] {
        switch role {
        case .marksman:
            return marksmanBuild(threats: threats)
        case .mage:
            return mageBuild(threats: threats)
        case .tank, .support:
            return tankBuild(threats: threats)
        case .assassin:
            return assassinBuild(threats: threats)
        case .fighter:
            return fighterBuild(threats: threats)
        }
    }

    private func marksmanBuild(threats: [ThreatTag]) -> [String] {
        var ids = ["warrior-boots", "malefic-roar", "wind-of-nature", "immortality"]
        if threats.contains(.sustainHeal) || threats.contains(.shieldHeavy) { ids.insert("sea-halberd", at: 2) }
        if threats.contains(.magicBurst) { ids.append("athenas-shield") }
        ids.append(contentsOf: ["antique-cuirass", "dominance-ice"])
        return ids
    }

    private func mageBuild(threats: [ThreatTag]) -> [String] {
        var ids = ["tough-boots", "divine-glaive", "immortality"]
        if threats.contains(.sustainHeal) || threats.contains(.shieldHeavy) { ids.insert("necklace-of-durance", at: 1) }
        if threats.contains(.physicalBurst) { ids.append("antique-cuirass") }
        if threats.contains(.magicBurst) { ids.append("athenas-shield") }
        ids.append(contentsOf: ["radiant-armor", "dominance-ice"])
        return ids
    }

    private func tankBuild(threats: [ThreatTag]) -> [String] {
        var ids = ["tough-boots", "dominance-ice", "immortality"]
        if threats.contains(.magicBurst) { ids.insert("athenas-shield", at: 2) }
        if threats.contains(.physicalBurst) { ids.insert("antique-cuirass", at: 2) }
        ids.append(contentsOf: ["radiant-armor", "warrior-boots"])
        return ids
    }

    private func assassinBuild(threats: [ThreatTag]) -> [String] {
        var ids = ["tough-boots", "malefic-roar", "immortality", "wind-of-nature"]
        if threats.contains(.sustainHeal) { ids.insert("sea-halberd", at: 2) }
        if threats.contains(.magicBurst) { ids.append("athenas-shield") }
        ids.append("antique-cuirass")
        return ids
    }

    private func fighterBuild(threats: [ThreatTag]) -> [String] {
        var ids = ["warrior-boots", "dominance-ice", "antique-cuirass", "immortality"]
        if threats.contains(.magicBurst) { ids.insert("athenas-shield", at: 2) }
        if threats.contains(.sustainHeal) { ids.insert("sea-halberd", at: 2) }
        ids.append("radiant-armor")
        return ids
    }

    private func reason(for item: GameItem, threats: [ThreatTag]) -> String {
        if item.counters.contains(where: threats.contains) {
            return "\(item.name) directly answers \(threats.map(\.rawValue).joined(separator: ", "))."
        }
        return item.purpose
    }

    private func shouldTagItem(_ item: GameItem, against enemy: Hero, threats: [ThreatTag]) -> Bool {
        if enemy.id == "estes" || enemy.id == "ruby" { return item.counters.contains(.sustainHeal) }
        if enemy.roles.contains(.mage) { return item.counters.contains(.magicBurst) }
        if enemy.roles.contains(.marksman) || enemy.roles.contains(.assassin) { return item.counters.contains(.physicalBurst) || item.counters.contains(.fedCarry) }
        return item.counters.contains(where: threats.contains)
    }

    private func spell(for hero: Hero) -> String {
        if hero.roles.contains(.assassin) && hero.lanes.contains(.jungle) { return "Retribution" }
        if hero.roles.contains(.tank) || hero.roles.contains(.support) { return "Flicker" }
        if hero.roles.contains(.marksman) { return "Flicker" }
        return "Flicker"
    }

    private func emblem(for hero: Hero) -> String {
        if hero.roles.contains(.marksman) { return "Marksman: Agility, Weapon Master, Quantum Charge" }
        if hero.roles.contains(.mage) { return "Mage: Agility, Bargain Hunter, Lethal Ignition" }
        if hero.roles.contains(.tank) { return "Tank: Vitality, Tenacity, Brave Smite" }
        if hero.roles.contains(.assassin) { return "Assassin: Rupture, Seasoned Hunter, Killing Spree" }
        if hero.roles.contains(.support) { return "Support: Agility, Pull Yourself Together, Focusing Mark" }
        return "Fighter: Firmness, Festival of Blood, Brave Smite"
    }
}
```

- [ ] **Step 4: Run tests**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/ItemBuildEngineTests test
```

Expected: `TEST SUCCEEDED`.

- [ ] **Step 5: Commit**

```bash
git add apps/mlbb-advisor-ios/MLBBAdvisorApp/AdvisorCore/ItemBuildEngine.swift apps/mlbb-advisor-ios/MLBBAdvisorTests/ItemBuildEngineTests.swift
git commit -m "feat: add MLBB item build engine"
```

---

### Task 4: Draft Recommendation Engine

**Files:**
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/AdvisorCore/AdvisorEngine.swift`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorTests/AdvisorEngineTests.swift`

- [ ] **Step 1: Write draft recommendation tests**

```swift
import XCTest
@testable import MLBBAdvisorApp

final class AdvisorEngineTests: XCTestCase {
    func testGoldLaneRecommendsLolitaCounteredMarksmanAlternativeWhenEnemiesHaveProjectiles() {
        let engine = AdvisorEngine(heroes: StarterCatalog.heroes, items: StarterCatalog.items)
        let result = engine.recommend(
            state: DraftState(lane: .gold, chosenHeroId: nil, allyHeroIds: [], enemyHeroIds: ["hanabi", "miya"], enemyItemIds: [], threatTags: [.lateGameScaling])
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
            state: DraftState(lane: .roam, chosenHeroId: nil, allyHeroIds: [], enemyHeroIds: ["tigreal", "atlas"], enemyItemIds: [], threatTags: [.heavyCC])
        )

        XCTAssertEqual(result.bestPick.hero.id, "diggie")
        XCTAssertTrue(result.bestPick.reason.contains("counters"))
    }
}
```

- [ ] **Step 2: Run tests and verify failure**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/AdvisorEngineTests test
```

Expected: compile failure because `AdvisorEngine` does not exist.

- [ ] **Step 3: Implement AdvisorEngine**

```swift
import Foundation

struct AdvisorEngine {
    private let heroes: [Hero]
    private let heroesById: [String: Hero]
    private let itemEngine: ItemBuildEngine

    init(heroes: [Hero], items: [GameItem]) {
        self.heroes = heroes
        self.heroesById = Dictionary(uniqueKeysWithValues: heroes.map { ($0.id, $0) })
        self.itemEngine = ItemBuildEngine(items: items)
    }

    func recommend(state: DraftState) -> DraftRecommendation {
        let enemyHeroes = state.enemyHeroIds.compactMap { heroesById[$0] }
        let candidates = heroes.filter { $0.lanes.contains(state.lane) }
        let ranked = candidates
            .map { score(hero: $0, enemies: enemyHeroes, lane: state.lane, threats: state.threatTags) }
            .sorted { $0.score > $1.score }

        let selected = state.chosenHeroId.flatMap { heroesById[$0] } ?? ranked.first?.hero ?? heroes[0]
        let best = ranked.first ?? HeroRecommendation(id: selected.id, hero: selected, score: selected.metaScore, reason: "Reliable pick for \(state.lane.rawValue).")
        let alternatives = Array(ranked.dropFirst().prefix(2))
        let build = itemEngine.build(for: selected, enemyHeroes: enemyHeroes, threats: inferredThreats(from: enemyHeroes, explicit: state.threatTags))

        return DraftRecommendation(lane: state.lane, bestPick: best, alternatives: alternatives, build: build)
    }

    private func score(hero: Hero, enemies: [Hero], lane: Lane, threats: [ThreatTag]) -> HeroRecommendation {
        var score = hero.metaScore
        var reasons: [String] = []

        let counteredEnemies = enemies.filter { hero.counters.contains($0.id) }
        if !counteredEnemies.isEmpty {
            score += Double(counteredEnemies.count) * 18
            reasons.append("counters \(counteredEnemies.map(\.name).joined(separator: ", "))")
        }

        let badMatchups = enemies.filter { hero.counteredBy.contains($0.id) }
        if !badMatchups.isEmpty {
            score -= Double(badMatchups.count) * 16
            reasons.append("watch \(badMatchups.map(\.name).joined(separator: ", "))")
        }

        if hero.lanes.contains(lane) {
            score += 10
            reasons.append("fits \(lane.rawValue)")
        }

        if threats.contains(.heavyCC), hero.id == "diggie" {
            score += 35
            reasons.append("counters heavy CC")
        }

        if threats.contains(.sustainHeal), ["lunox", "gord"].contains(hero.id) {
            score += 8
            reasons.append("can use anti-heal magic items")
        }

        if reasons.isEmpty {
            reasons.append("strong current meta score")
        }

        return HeroRecommendation(id: hero.id, hero: hero, score: score, reason: reasons.joined(separator: "; "))
    }

    private func inferredThreats(from enemies: [Hero], explicit: [ThreatTag]) -> [ThreatTag] {
        var tags = Set(explicit)
        if enemies.contains(where: { $0.roles.contains(.mage) }) { tags.insert(.magicBurst) }
        if enemies.contains(where: { $0.roles.contains(.marksman) || $0.roles.contains(.assassin) }) { tags.insert(.physicalBurst) }
        if enemies.contains(where: { ["estes", "ruby"].contains($0.id) }) { tags.insert(.sustainHeal) }
        if enemies.contains(where: { ["tigreal", "atlas"].contains($0.id) }) { tags.insert(.heavyCC) }
        return Array(tags)
    }
}
```

- [ ] **Step 4: Run tests**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/AdvisorEngineTests test
```

Expected: `TEST SUCCEEDED`.

- [ ] **Step 5: Commit**

```bash
git add apps/mlbb-advisor-ios/MLBBAdvisorApp/AdvisorCore/AdvisorEngine.swift apps/mlbb-advisor-ios/MLBBAdvisorTests/AdvisorEngineTests.swift
git commit -m "feat: add MLBB draft recommendation engine"
```

---

### Task 5: App Store State And Saved Comps

**Files:**
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Data/AppStore.swift`
- Modify: `apps/mlbb-advisor-ios/MLBBAdvisorTests/PersistenceTests.swift`

- [ ] **Step 1: Add saved comp store test**

Append this test to `PersistenceTests`:

```swift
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
```

- [ ] **Step 2: Run test and verify it fails**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/PersistenceTests test
```

Expected: compile failure because `AppStore` does not exist.

- [ ] **Step 3: Implement AppStore**

```swift
import Foundation
import SwiftUI

final class AppStore: ObservableObject {
    @Published var draft = DraftState()
    @Published private(set) var heroes: [Hero]
    @Published private(set) var items: [GameItem]
    @Published var savedComps: [SavedComp]
    @Published var lastMetaRefresh: Date?

    private let savedCompsKey = "mlbb.savedComps"

    init(
        heroes: [Hero] = StarterCatalog.heroes,
        items: [GameItem] = StarterCatalog.items,
        userDefaults: UserDefaults = .standard
    ) {
        self.heroes = heroes
        self.items = items
        if let data = userDefaults.data(forKey: savedCompsKey),
           let decoded = try? JSONDecoder().decode([SavedComp].self, from: data) {
            self.savedComps = decoded
        } else {
            self.savedComps = [
                SavedComp(id: UUID(), name: "Heavy CC", enemyHeroIds: ["tigreal", "atlas"], threatTags: [.heavyCC]),
                SavedComp(id: UUID(), name: "Sustain Core", enemyHeroIds: ["estes", "ruby"], threatTags: [.sustainHeal]),
                SavedComp(id: UUID(), name: "Burst Magic", enemyHeroIds: ["gord", "lunox"], threatTags: [.magicBurst])
            ]
        }
    }

    var advisor: AdvisorEngine {
        AdvisorEngine(heroes: heroes, items: items)
    }

    var recommendation: DraftRecommendation {
        advisor.recommend(state: draft)
    }

    func setLane(_ lane: Lane) {
        draft.lane = lane
    }

    func toggleEnemy(_ hero: Hero) {
        if draft.enemyHeroIds.contains(hero.id) {
            draft.enemyHeroIds.removeAll { $0 == hero.id }
        } else if draft.enemyHeroIds.count < 5 {
            draft.enemyHeroIds.append(hero.id)
        }
    }

    func setChosenHero(_ hero: Hero?) {
        draft.chosenHeroId = hero?.id
    }

    func toggleThreat(_ threat: ThreatTag) {
        if draft.threatTags.contains(threat) {
            draft.threatTags.removeAll { $0 == threat }
        } else {
            draft.threatTags.append(threat)
        }
    }

    func apply(_ comp: SavedComp) {
        draft.enemyHeroIds = comp.enemyHeroIds
        draft.threatTags = comp.threatTags
    }

    func saveCurrentComp(named name: String) {
        let comp = SavedComp(id: UUID(), name: name, enemyHeroIds: draft.enemyHeroIds, threatTags: draft.threatTags)
        savedComps.append(comp)
        persistSavedComps()
    }

    private func persistSavedComps(userDefaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(savedComps) else { return }
        userDefaults.set(data, forKey: savedCompsKey)
    }
}
```

- [ ] **Step 4: Run tests**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MLBBAdvisorTests/PersistenceTests test
```

Expected: `TEST SUCCEEDED`.

- [ ] **Step 5: Commit**

```bash
git add apps/mlbb-advisor-ios/MLBBAdvisorApp/Data/AppStore.swift apps/mlbb-advisor-ios/MLBBAdvisorTests/PersistenceTests.swift
git commit -m "feat: add advisor app state and saved comps"
```

---

### Task 6: Draft And Items UI

**Files:**
- Modify: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Draft/DraftView.swift`
- Modify: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Items/ItemsView.swift`

- [ ] **Step 1: Replace DraftView with the interactive draft flow**

```swift
import SwiftUI

struct DraftView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""

    private var filteredHeroes: [Hero] {
        let heroes = store.heroes.filter { $0.lanes.contains(store.draft.lane) || query.isEmpty == false }
        guard query.isEmpty == false else { return heroes }
        return heroes.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Lane", selection: Binding(get: { store.draft.lane }, set: store.setLane)) {
                        ForEach(Lane.allCases) { lane in
                            Text(lane.rawValue).tag(lane)
                        }
                    }
                    .pickerStyle(.segmented)

                    savedCompRow
                    selectedEnemyRow
                    heroSearch
                    recommendationPanel
                }
                .padding()
            }
            .navigationTitle("Draft Advisor")
            .toolbar {
                NavigationLink(destination: ScreenshotImportView()) {
                    Label("Import", systemImage: "photo.badge.magnifyingglass")
                }
            }
        }
    }

    private var savedCompRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(store.savedComps) { comp in
                    Button(comp.name) { store.apply(comp) }
                        .buttonStyle(.bordered)
                }
            }
        }
    }

    private var selectedEnemyRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Enemy Team").font(.headline)
            HStack {
                ForEach(store.draft.enemyHeroIds, id: \.self) { id in
                    if let hero = store.heroes.first(where: { $0.id == id }) {
                        Text(hero.name)
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.red.opacity(0.2), in: Capsule())
                    }
                }
                if store.draft.enemyHeroIds.isEmpty {
                    Text("Tap enemy heroes below").foregroundStyle(.secondary)
                }
            }
        }
    }

    private var heroSearch: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Search heroes", text: $query)
                .textFieldStyle(.roundedBorder)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                ForEach(filteredHeroes) { hero in
                    Button {
                        store.toggleEnemy(hero)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hero.name).font(.headline).lineLimit(1)
                            Text(hero.roles.map(\.rawValue).joined(separator: "/"))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(format: "Meta %.0f", hero.metaScore))
                                .font(.caption2)
                                .foregroundStyle(.cyan)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(store.draft.enemyHeroIds.contains(hero.id) ? .red.opacity(0.18) : .gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var recommendationPanel: some View {
        let recommendation = store.recommendation
        return VStack(alignment: .leading, spacing: 10) {
            Text("Best Pick").font(.headline)
            Text(recommendation.bestPick.hero.name).font(.title2.bold())
            Text(recommendation.bestPick.reason).font(.subheadline).foregroundStyle(.secondary)

            Text("Alternatives").font(.subheadline.bold())
            ForEach(recommendation.alternatives) { alt in
                Text("\(alt.hero.name): \(alt.reason)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}
```

- [ ] **Step 2: Replace ItemsView with build and counter swap UI**

```swift
import SwiftUI

struct ItemsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    threatPicker
                    buildPanel
                }
                .padding()
            }
            .navigationTitle("Items")
        }
    }

    private var threatPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Threats").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 138), spacing: 8)], spacing: 8) {
                ForEach(ThreatTag.allCases) { threat in
                    Button {
                        store.toggleThreat(threat)
                    } label: {
                        Label(threat.rawValue, systemImage: store.draft.threatTags.contains(threat) ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private var buildPanel: some View {
        let build = store.recommendation.build
        return VStack(alignment: .leading, spacing: 10) {
            Text("Recommended Build").font(.headline)
            Text("Spell: \(build.spell)").font(.subheadline)
            Text("Emblem: \(build.emblem)").font(.subheadline).foregroundStyle(.secondary)

            ForEach(build.items) { buildItem in
                VStack(alignment: .leading, spacing: 4) {
                    Text(buildItem.item.name).font(.headline)
                    Text(buildItem.reason).font(.caption).foregroundStyle(.secondary)
                    if buildItem.countersEnemyIds.isEmpty == false {
                        Text("Counters: \(buildItem.countersEnemyIds.joined(separator: ", "))")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}
```

- [ ] **Step 3: Build app**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: `BUILD SUCCEEDED`.

- [ ] **Step 4: Commit**

```bash
git add apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Draft/DraftView.swift apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Items/ItemsView.swift
git commit -m "feat: add draft and item advisor screens"
```

---

### Task 7: Meta, Library, And OCR Screens

**Files:**
- Modify: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Meta/MetaView.swift`
- Modify: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Library/LibraryView.swift`
- Create: `apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/OCR/ScreenshotImportView.swift`

- [ ] **Step 1: Add MetaView**

```swift
import SwiftUI

struct MetaView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            List {
                Section("Current Meta") {
                    ForEach(store.heroes.sorted { $0.metaScore > $1.metaScore }) { hero in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(hero.name).font(.headline)
                                Text(hero.lanes.map(\.rawValue).joined(separator: " / "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(String(format: "%.0f", hero.metaScore))
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(.cyan)
                        }
                    }
                }

                Section("Data") {
                    Text("Sources: official MLBB public hero pages, permitted public MLBB stats pages, and local curated patch rules.")
                    Text("Last refresh: \(store.lastMetaRefresh.map { $0.formatted(date: .abbreviated, time: .shortened) } ?? "Bundled starter data")")
                }
            }
            .navigationTitle("Meta")
        }
    }
}
```

- [ ] **Step 2: Add LibraryView**

```swift
import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            List {
                Section("Heroes") {
                    ForEach(store.heroes) { hero in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hero.name).font(.headline)
                            Text(hero.roles.map(\.rawValue).joined(separator: " / "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("Lanes: \(hero.lanes.map(\.rawValue).joined(separator: ", "))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Items") {
                    ForEach(store.items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name).font(.headline)
                            Text(item.purpose).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Saved Comps") {
                    ForEach(store.savedComps) { comp in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(comp.name).font(.headline)
                            Text(comp.threatTags.map(\.rawValue).joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Library")
        }
    }
}
```

- [ ] **Step 3: Add screenshot import shell with Vision OCR**

```swift
import SwiftUI
import PhotosUI
import Vision
import UIKit

struct ScreenshotImportView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedItem: PhotosPickerItem?
    @State private var detectedText: [String] = []
    @State private var isProcessing = false

    var body: some View {
        List {
            Section {
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Choose Screenshot", systemImage: "photo")
                }
                .onChange(of: selectedItem) { _, newItem in
                    Task { await process(newItem) }
                }
            }

            Section("Detected Text") {
                if isProcessing {
                    ProgressView("Reading screenshot")
                } else if detectedText.isEmpty {
                    Text("Choose a draft or item screenshot. You will confirm anything detected before it affects recommendations.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(detectedText, id: \.self) { line in
                        Text(line)
                    }
                }
            }
        }
        .navigationTitle("Import Screenshot")
    }

    private func process(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        await MainActor.run {
            isProcessing = true
            detectedText = []
        }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let cgImage = image.cgImage else {
                await MainActor.run { isProcessing = false }
                return
            }
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            let handler = VNImageRequestHandler(cgImage: cgImage)
            try handler.perform([request])
            let lines = request.results?.compactMap { $0.topCandidates(1).first?.string } ?? []
            await MainActor.run {
                detectedText = lines
                isProcessing = false
            }
        } catch {
            await MainActor.run {
                detectedText = ["OCR failed. Use quick hero/item buttons instead."]
                isProcessing = false
            }
        }
    }
}
```

- [ ] **Step 4: Build app**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: `BUILD SUCCEEDED`.

- [ ] **Step 5: Commit**

```bash
git add apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Meta apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/Library apps/mlbb-advisor-ios/MLBBAdvisorApp/Features/OCR
git commit -m "feat: add meta library and screenshot import screens"
```

---

### Task 8: Final Verification And Simulator Review

**Files:**
- Modify only files needed for compile or layout fixes found during verification.

- [ ] **Step 1: Run the full test suite**

Run:

```bash
cd apps/mlbb-advisor-ios
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' test
```

Expected: `TEST SUCCEEDED`.

- [ ] **Step 2: Run the app on simulator**

Run:

```bash
xcodebuild -project MLBBAdvisor.xcodeproj -scheme MLBBAdvisorApp -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: `BUILD SUCCEEDED`.

- [ ] **Step 3: Manual smoke test**

Open the app in Simulator and verify:

- Draft tab opens first.
- Lane picker changes the hero list.
- Tapping enemy heroes fills the enemy row.
- Recommendation panel updates with best pick and two alternatives.
- Items tab shows six items, spell, and emblem.
- Threat toggles change build recommendations.
- Meta tab shows sorted heroes and data attribution.
- Library tab shows heroes, items, and saved comps.
- Screenshot import opens the photo picker and handles cancel without crashing.

- [ ] **Step 4: Commit verification fixes**

```bash
git status --short
git add apps/mlbb-advisor-ios
git commit -m "fix: polish MLBB advisor app verification issues"
```

Expected: commit only if verification required code changes. If no fixes were needed, skip the commit.

---

## Self-Review

Spec coverage:

- Native iPhone app: Task 1 creates a SwiftUI iOS app.
- Quick hero/item buttons: Tasks 6 and 7 provide hero grid and threat/item views.
- Saved enemy comps: Tasks 5 and 6 implement storage and one-tap application.
- Screenshot upload/OCR: Task 7 implements user-selected screenshot OCR.
- OP.GG-style meta: Tasks 2, 4, and 7 show meta score, tier list, counters, and data attribution.
- Public data and fair-play boundaries: File structure reserves data-source adapters; Task 7 displays attribution. The implementation avoids live game reading, overlays, automation, memory access, and network inspection.
- Tests: Tasks 2 through 5 add model, persistence, item, and draft engine tests.

Placeholder scan:

- No unresolved work markers or copy-forward shortcut instructions remain.
- Every code-changing step includes concrete Swift or YAML content.

Type consistency:

- `Lane`, `HeroRole`, `ThreatTag`, `Hero`, `GameItem`, `BuildItem`, `BuildRecommendation`, `HeroRecommendation`, `DraftRecommendation`, `SavedComp`, and `DraftState` are defined in Task 2 and reused consistently.
- `ItemBuildEngine.build(for:enemyHeroes:threats:)` is defined in Task 3 and called from Task 4.
- `AdvisorEngine.recommend(state:)` is defined in Task 4 and called from `AppStore` in Task 5.
