import Foundation

struct ItemBuildEngine {
    private let itemsById: [String: GameItem]

    init(items: [GameItem]) {
        self.itemsById = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
    }

    func build(for hero: Hero, enemyHeroes: [Hero], threats: [ThreatTag]) -> BuildRecommendation {
        let role = hero.roles.first ?? .fighter
        let itemIds = itemIdsFor(role: role, threats: threats)
        let buildItems = itemIds.compactMap { id -> BuildItem? in
            guard let item = itemsById[id] else { return nil }
            let enemyIds = enemyHeroes.filter { enemy in
                shouldTagItem(item, against: enemy, threats: threats)
            }.map(\.id)

            return BuildItem(
                id: "\(hero.id)-\(id)",
                item: item,
                reason: reason(for: item, threats: threats),
                countersEnemyIds: enemyIds
            )
        }

        return BuildRecommendation(
            heroId: hero.id,
            items: Array(buildItems.prefix(6)),
            spell: spell(for: hero),
            emblem: emblem(for: hero)
        )
    }

    private func itemIdsFor(role: HeroRole, threats: [ThreatTag]) -> [String] {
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
        if enemy.id == "estes" || enemy.id == "ruby" {
            return item.counters.contains(.sustainHeal)
        }
        if enemy.roles.contains(.mage) {
            return item.counters.contains(.magicBurst)
        }
        if enemy.roles.contains(.marksman) || enemy.roles.contains(.assassin) {
            return item.counters.contains(.physicalBurst) || item.counters.contains(.fedCarry)
        }
        return item.counters.contains(where: threats.contains)
    }

    private func spell(for hero: Hero) -> String {
        if hero.roles.contains(.assassin) && hero.lanes.contains(.jungle) {
            return "Retribution"
        }
        if hero.roles.contains(.tank) || hero.roles.contains(.support) {
            return "Flicker"
        }
        if hero.roles.contains(.marksman) {
            return "Flicker"
        }
        return "Flicker"
    }

    private func emblem(for hero: Hero) -> String {
        if hero.roles.contains(.marksman) {
            return "Marksman: Agility, Weapon Master, Quantum Charge"
        }
        if hero.roles.contains(.mage) {
            return "Mage: Agility, Bargain Hunter, Lethal Ignition"
        }
        if hero.roles.contains(.tank) {
            return "Tank: Vitality, Tenacity, Brave Smite"
        }
        if hero.roles.contains(.assassin) {
            return "Assassin: Rupture, Seasoned Hunter, Killing Spree"
        }
        if hero.roles.contains(.support) {
            return "Support: Agility, Pull Yourself Together, Focusing Mark"
        }
        return "Fighter: Firmness, Festival of Blood, Brave Smite"
    }
}
