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
