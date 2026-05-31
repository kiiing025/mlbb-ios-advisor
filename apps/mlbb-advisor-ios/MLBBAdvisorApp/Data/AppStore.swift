import Foundation
import SwiftUI

final class AppStore: ObservableObject {
    @Published var draft = DraftState()
    @Published private(set) var heroes: [Hero]
    @Published private(set) var items: [GameItem]
    @Published var savedComps: [SavedComp]
    @Published var lastMetaRefresh: Date?

    private let userDefaults: UserDefaults
    private let savedCompsKey = "mlbb.savedComps"

    init(
        heroes: [Hero] = StarterCatalog.heroes,
        items: [GameItem] = StarterCatalog.items,
        userDefaults: UserDefaults = .standard
    ) {
        self.heroes = heroes
        self.items = items
        self.userDefaults = userDefaults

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
        let comp = SavedComp(
            id: UUID(),
            name: name,
            enemyHeroIds: draft.enemyHeroIds,
            threatTags: draft.threatTags
        )
        savedComps.append(comp)
        persistSavedComps()
    }

    private func persistSavedComps() {
        guard let data = try? JSONEncoder().encode(savedComps) else { return }
        userDefaults.set(data, forKey: savedCompsKey)
    }
}
