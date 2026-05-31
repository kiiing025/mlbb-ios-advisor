import { starterHeroes, starterItems } from "./catalog";
import type {
  BuildRecommendation,
  DraftRecommendation,
  DraftState,
  GameItem,
  Hero,
  HeroRecommendation,
  HeroRole,
  ThreatTag
} from "./types";

export function createRecommendation(state: DraftState): DraftRecommendation {
  const heroes = state.heroes ?? starterHeroes;
  const items = state.items ?? starterItems;
  const heroesById = new Map(heroes.map((hero) => [hero.id, hero]));
  const enemyHeroes = state.enemyHeroIds.flatMap((id) => {
    const hero = heroesById.get(id);
    return hero ? [hero] : [];
  });
  const candidates = heroes.filter((hero) => hero.lanes.includes(state.lane));
  const ranked = candidates
    .map((hero) => scoreHero(hero, enemyHeroes, state))
    .sort((a, b) => b.score - a.score);
  const selectedHero = state.chosenHeroId ? heroesById.get(state.chosenHeroId) : ranked[0]?.hero;
  const heroForBuild = selectedHero ?? ranked[0]?.hero ?? heroes[0];
  const bestPick =
    ranked[0] ??
    ({
      id: heroForBuild.id,
      hero: heroForBuild,
      score: heroForBuild.metaScore,
      reason: `Reliable pick for ${state.lane}.`
    } satisfies HeroRecommendation);

  return {
    lane: state.lane,
    bestPick,
    alternatives: ranked.slice(1, 3),
    build: createBuild(heroForBuild, enemyHeroes, inferThreats(enemyHeroes, state.threatTags), items)
  };
}

function scoreHero(hero: Hero, enemyHeroes: Hero[], state: DraftState): HeroRecommendation {
  let score = hero.metaScore;
  const reasons: string[] = [];
  const counteredEnemies = enemyHeroes.filter((enemy) => hero.counters.includes(enemy.id));
  const badMatchups = enemyHeroes.filter((enemy) => hero.counteredBy.includes(enemy.id));

  if (counteredEnemies.length > 0) {
    score += counteredEnemies.length * 18;
    reasons.push(`counters ${counteredEnemies.map((enemy) => enemy.name).join(", ")}`);
  }
  if (badMatchups.length > 0) {
    score -= badMatchups.length * 16;
    reasons.push(`watch ${badMatchups.map((enemy) => enemy.name).join(", ")}`);
  }
  if (hero.lanes.includes(state.lane)) {
    score += 10;
    reasons.push(`fits ${state.lane}`);
  }
  if (state.threatTags.includes("Heavy CC") && hero.id === "diggie") {
    score += 35;
    reasons.push("counters heavy CC");
  }
  if (state.threatTags.includes("Sustain/Heal") && ["lunox", "gord"].includes(hero.id)) {
    score += 8;
    reasons.push("can use anti-heal magic items");
  }

  return {
    id: hero.id,
    hero,
    score,
    reason: reasons.length > 0 ? reasons.join("; ") : "strong current meta score"
  };
}

function createBuild(hero: Hero, enemyHeroes: Hero[], threats: ThreatTag[], items: GameItem[]): BuildRecommendation {
  const itemsById = new Map(items.map((item) => [item.id, item]));
  const itemIds = itemIdsFor(hero.roles[0] ?? "Fighter", threats);
  const buildItems = itemIds
    .map((id) => itemsById.get(id))
    .filter((item): item is GameItem => Boolean(item))
    .slice(0, 6)
    .map((item) => ({
      id: `${hero.id}-${item.id}`,
      item,
      reason: reasonFor(item, threats),
      countersEnemyIds: enemyHeroes.filter((enemy) => shouldTagItem(item, enemy, threats)).map((enemy) => enemy.id)
    }));

  return {
    heroId: hero.id,
    items: buildItems,
    spell: spellFor(hero),
    emblem: emblemFor(hero)
  };
}

function itemIdsFor(role: HeroRole, threats: ThreatTag[]): string[] {
  if (role === "Marksman") {
    const ids = ["warrior-boots", "malefic-roar", "wind-of-nature", "immortality"];
    if (threats.includes("Sustain/Heal") || threats.includes("Shield Heavy")) ids.splice(2, 0, "sea-halberd");
    if (threats.includes("Magic Burst")) ids.push("athenas-shield");
    return [...ids, "antique-cuirass", "dominance-ice"];
  }
  if (role === "Mage") {
    const ids = ["tough-boots", "divine-glaive", "immortality"];
    if (threats.includes("Sustain/Heal") || threats.includes("Shield Heavy")) ids.splice(1, 0, "necklace-of-durance");
    if (threats.includes("Physical Burst")) ids.push("antique-cuirass");
    if (threats.includes("Magic Burst")) ids.push("athenas-shield");
    return [...ids, "radiant-armor", "dominance-ice"];
  }
  if (role === "Tank" || role === "Support") {
    const ids = ["tough-boots", "dominance-ice", "immortality"];
    if (threats.includes("Magic Burst")) ids.splice(2, 0, "athenas-shield");
    if (threats.includes("Physical Burst")) ids.splice(2, 0, "antique-cuirass");
    return [...ids, "radiant-armor", "warrior-boots"];
  }
  if (role === "Assassin") {
    const ids = ["tough-boots", "malefic-roar", "immortality", "wind-of-nature"];
    if (threats.includes("Sustain/Heal")) ids.splice(2, 0, "sea-halberd");
    if (threats.includes("Magic Burst")) ids.push("athenas-shield");
    return [...ids, "antique-cuirass"];
  }

  const ids = ["warrior-boots", "dominance-ice", "antique-cuirass", "immortality"];
  if (threats.includes("Magic Burst")) ids.splice(2, 0, "athenas-shield");
  if (threats.includes("Sustain/Heal")) ids.splice(2, 0, "sea-halberd");
  return [...ids, "radiant-armor"];
}

function reasonFor(item: GameItem, threats: ThreatTag[]): string {
  const matchedThreats = threats.filter((threat) => item.counters.includes(threat));
  if (matchedThreats.length > 0) {
    return `${item.name} directly answers ${matchedThreats.join(", ")}.`;
  }
  return item.purpose;
}

function shouldTagItem(item: GameItem, enemy: Hero, threats: ThreatTag[]): boolean {
  if (enemy.id === "estes" || enemy.id === "ruby") return item.counters.includes("Sustain/Heal");
  if (enemy.roles.includes("Mage")) return item.counters.includes("Magic Burst");
  if (enemy.roles.includes("Marksman") || enemy.roles.includes("Assassin")) {
    return item.counters.includes("Physical Burst") || item.counters.includes("Fed Carry");
  }
  return threats.some((threat) => item.counters.includes(threat));
}

function inferThreats(enemyHeroes: Hero[], explicit: ThreatTag[]): ThreatTag[] {
  const tags = new Set(explicit);
  if (enemyHeroes.some((enemy) => enemy.roles.includes("Mage"))) tags.add("Magic Burst");
  if (enemyHeroes.some((enemy) => enemy.roles.includes("Marksman") || enemy.roles.includes("Assassin"))) {
    tags.add("Physical Burst");
  }
  if (enemyHeroes.some((enemy) => ["estes", "ruby"].includes(enemy.id))) tags.add("Sustain/Heal");
  if (enemyHeroes.some((enemy) => ["tigreal", "atlas"].includes(enemy.id))) tags.add("Heavy CC");
  return [...tags];
}

function spellFor(hero: Hero): string {
  if (hero.roles.includes("Assassin") && hero.lanes.includes("Jungle")) return "Retribution";
  return "Flicker";
}

function emblemFor(hero: Hero): string {
  if (hero.roles.includes("Marksman")) return "Marksman: Agility, Weapon Master, Quantum Charge";
  if (hero.roles.includes("Mage")) return "Mage: Agility, Bargain Hunter, Lethal Ignition";
  if (hero.roles.includes("Tank")) return "Tank: Vitality, Tenacity, Brave Smite";
  if (hero.roles.includes("Assassin")) return "Assassin: Rupture, Seasoned Hunter, Killing Spree";
  if (hero.roles.includes("Support")) return "Support: Agility, Pull Yourself Together, Focusing Mark";
  return "Fighter: Firmness, Festival of Blood, Brave Smite";
}
