export type Lane = "Gold" | "EXP" | "Mid" | "Roam" | "Jungle";

export type HeroRole =
  | "Tank"
  | "Fighter"
  | "Assassin"
  | "Mage"
  | "Marksman"
  | "Support";

export type ThreatTag =
  | "Heavy CC"
  | "Magic Burst"
  | "Physical Burst"
  | "Sustain/Heal"
  | "Shield Heavy"
  | "Late Game"
  | "Fed Carry";

export type Hero = {
  id: string;
  name: string;
  roles: HeroRole[];
  lanes: Lane[];
  counters: string[];
  counteredBy: string[];
  synergies: string[];
  metaScore: number;
};

export type GameItem = {
  id: string;
  name: string;
  purpose: string;
  counters: ThreatTag[];
};

export type BuildItem = {
  id: string;
  item: GameItem;
  reason: string;
  countersEnemyIds: string[];
};

export type BuildRecommendation = {
  heroId: string;
  items: BuildItem[];
  spell: string;
  emblem: string;
};

export type HeroRecommendation = {
  id: string;
  hero: Hero;
  score: number;
  reason: string;
};

export type DraftRecommendation = {
  lane: Lane;
  bestPick: HeroRecommendation;
  alternatives: HeroRecommendation[];
  build: BuildRecommendation;
};

export type SavedComp = {
  id: string;
  name: string;
  enemyHeroIds: string[];
  threatTags: ThreatTag[];
};

export type DraftState = {
  lane: Lane;
  chosenHeroId?: string;
  allyHeroIds?: string[];
  enemyHeroIds: string[];
  enemyItemIds?: string[];
  threatTags: ThreatTag[];
  heroes?: Hero[];
  items?: GameItem[];
};
