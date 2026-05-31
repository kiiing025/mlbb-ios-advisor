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
