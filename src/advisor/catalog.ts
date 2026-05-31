import type { GameItem, Hero, SavedComp } from "./types";

export const starterHeroes: Hero[] = [
  { id: "miya", name: "Miya", roles: ["Marksman"], lanes: ["Gold"], counters: ["hanabi"], counteredBy: ["lolita", "saber"], synergies: ["tigreal"], metaScore: 70 },
  { id: "bruno", name: "Bruno", roles: ["Marksman"], lanes: ["Gold"], counters: ["layla", "hanabi"], counteredBy: ["lolita", "karina"], synergies: ["rafaela"], metaScore: 82 },
  { id: "beatrix", name: "Beatrix", roles: ["Marksman"], lanes: ["Gold"], counters: ["miya", "layla"], counteredBy: ["saber", "franco"], synergies: ["tigreal"], metaScore: 84 },
  { id: "tigreal", name: "Tigreal", roles: ["Tank"], lanes: ["Roam"], counters: ["miya", "layla"], counteredBy: ["diggie"], synergies: ["beatrix", "gord"], metaScore: 80 },
  { id: "atlas", name: "Atlas", roles: ["Tank"], lanes: ["Roam"], counters: ["hanabi", "miya"], counteredBy: ["diggie"], synergies: ["gord"], metaScore: 78 },
  { id: "diggie", name: "Diggie", roles: ["Support"], lanes: ["Roam"], counters: ["tigreal", "atlas"], counteredBy: ["saber"], synergies: ["bruno"], metaScore: 77 },
  { id: "gord", name: "Gord", roles: ["Mage"], lanes: ["Mid"], counters: ["tigreal", "atlas"], counteredBy: ["saber", "karina"], synergies: ["tigreal"], metaScore: 86 },
  { id: "lunox", name: "Lunox", roles: ["Mage"], lanes: ["Mid"], counters: ["uranus", "esmeralda"], counteredBy: ["saber"], synergies: ["atlas"], metaScore: 83 },
  { id: "saber", name: "Saber", roles: ["Assassin"], lanes: ["Jungle", "Roam"], counters: ["beatrix", "gord"], counteredBy: ["diggie", "tigreal"], synergies: ["angela"], metaScore: 79 },
  { id: "karina", name: "Karina", roles: ["Assassin"], lanes: ["Jungle"], counters: ["miya", "gord"], counteredBy: ["kaja"], synergies: ["atlas"], metaScore: 81 },
  { id: "ruby", name: "Ruby", roles: ["Fighter"], lanes: ["EXP"], counters: ["chou", "zilong"], counteredBy: ["lunox"], synergies: ["angela"], metaScore: 82 },
  { id: "yu-zhong", name: "Yu Zhong", roles: ["Fighter"], lanes: ["EXP"], counters: ["layla", "hanabi"], counteredBy: ["valir"], synergies: ["tigreal"], metaScore: 84 },
  { id: "estes", name: "Estes", roles: ["Support"], lanes: ["Roam"], counters: ["poke"], counteredBy: ["anti-heal"], synergies: ["ruby"], metaScore: 76 },
  { id: "lolita", name: "Lolita", roles: ["Support", "Tank"], lanes: ["Roam"], counters: ["miya", "bruno", "beatrix"], counteredBy: ["diggie"], synergies: ["gord"], metaScore: 85 }
];

export const starterItems: GameItem[] = [
  { id: "tough-boots", name: "Tough Boots", purpose: "Reduces magic damage and crowd-control duration.", counters: ["Heavy CC", "Magic Burst"] },
  { id: "warrior-boots", name: "Warrior Boots", purpose: "Adds armor against physical lane pressure.", counters: ["Physical Burst"] },
  { id: "dominance-ice", name: "Dominance Ice", purpose: "Cuts healing and attack speed around you.", counters: ["Sustain/Heal", "Physical Burst"] },
  { id: "sea-halberd", name: "Sea Halberd", purpose: "Adds anti-heal for physical damage heroes.", counters: ["Sustain/Heal", "Shield Heavy"] },
  { id: "necklace-of-durance", name: "Necklace of Durance", purpose: "Adds anti-heal for magic damage heroes.", counters: ["Sustain/Heal", "Shield Heavy"] },
  { id: "athenas-shield", name: "Athena's Shield", purpose: "Blocks repeated magic burst combos.", counters: ["Magic Burst"] },
  { id: "radiant-armor", name: "Radiant Armor", purpose: "Reduces sustained magic damage over time.", counters: ["Magic Burst"] },
  { id: "antique-cuirass", name: "Antique Cuirass", purpose: "Reduces repeated physical skill burst.", counters: ["Physical Burst"] },
  { id: "wind-of-nature", name: "Wind of Nature", purpose: "Gives marksmen a short physical immunity window.", counters: ["Physical Burst", "Fed Carry"] },
  { id: "immortality", name: "Immortality", purpose: "Adds a revive for late-game team fights.", counters: ["Fed Carry", "Late Game"] },
  { id: "malefic-roar", name: "Malefic Roar", purpose: "Breaks through high physical defense.", counters: ["Late Game"] },
  { id: "divine-glaive", name: "Divine Glaive", purpose: "Breaks through high magic defense.", counters: ["Late Game"] }
];

export const starterSavedComps: SavedComp[] = [
  { id: "heavy-cc", name: "Heavy CC", enemyHeroIds: ["tigreal", "atlas"], threatTags: ["Heavy CC"] },
  { id: "sustain-core", name: "Sustain Core", enemyHeroIds: ["estes", "ruby"], threatTags: ["Sustain/Heal"] },
  { id: "burst-magic", name: "Burst Magic", enemyHeroIds: ["gord", "lunox"], threatTags: ["Magic Burst"] }
];
