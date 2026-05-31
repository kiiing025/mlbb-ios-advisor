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
        let best = ranked.first ?? HeroRecommendation(
            id: selected.id,
            hero: selected,
            score: selected.metaScore,
            reason: "Reliable pick for \(state.lane.rawValue)."
        )
        let alternatives = Array(ranked.dropFirst().prefix(2))
        let build = itemEngine.build(
            for: selected,
            enemyHeroes: enemyHeroes,
            threats: inferredThreats(from: enemyHeroes, explicit: state.threatTags)
        )

        return DraftRecommendation(lane: state.lane, bestPick: best, alternatives: alternatives, build: build)
    }

    private func score(hero: Hero, enemies: [Hero], lane: Lane, threats: [ThreatTag]) -> HeroRecommendation {
        var score = hero.metaScore
        var reasons: [String] = []

        let counteredEnemies = enemies.filter { hero.counters.contains($0.id) }
        if counteredEnemies.isEmpty == false {
            score += Double(counteredEnemies.count) * 18
            reasons.append("counters \(counteredEnemies.map(\.name).joined(separator: ", "))")
        }

        let badMatchups = enemies.filter { hero.counteredBy.contains($0.id) }
        if badMatchups.isEmpty == false {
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
        if enemies.contains(where: { $0.roles.contains(.mage) }) {
            tags.insert(.magicBurst)
        }
        if enemies.contains(where: { $0.roles.contains(.marksman) || $0.roles.contains(.assassin) }) {
            tags.insert(.physicalBurst)
        }
        if enemies.contains(where: { ["estes", "ruby"].contains($0.id) }) {
            tags.insert(.sustainHeal)
        }
        if enemies.contains(where: { ["tigreal", "atlas"].contains($0.id) }) {
            tags.insert(.heavyCC)
        }
        return Array(tags)
    }
}
