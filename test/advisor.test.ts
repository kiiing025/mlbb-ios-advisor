import { describe, expect, it } from "vitest";
import { createRecommendation, starterHeroes, starterItems } from "../src/advisor";

describe("createRecommendation", () => {
  it("recommends Diggie for roam against heavy engage tanks", () => {
    const result = createRecommendation({
      lane: "Roam",
      enemyHeroIds: ["tigreal", "atlas"],
      threatTags: ["Heavy CC"],
      heroes: starterHeroes,
      items: starterItems
    });

    expect(result.bestPick.hero.id).toBe("diggie");
    expect(result.bestPick.reason).toContain("counters");
    expect(result.alternatives).toHaveLength(2);
  });

  it("adds anti-heal to a marksman build against Estes", () => {
    const result = createRecommendation({
      lane: "Gold",
      chosenHeroId: "bruno",
      enemyHeroIds: ["estes"],
      threatTags: ["Sustain/Heal"],
      heroes: starterHeroes,
      items: starterItems
    });

    expect(result.build.items.map((item) => item.item.id)).toContain("sea-halberd");
    expect(result.build.spell).toBe("Flicker");
    expect(result.build.emblem).toContain("Marksman");
  });

  it("prioritizes Athena's Shield when magic burst is flagged", () => {
    const result = createRecommendation({
      lane: "Roam",
      chosenHeroId: "tigreal",
      enemyHeroIds: ["gord"],
      threatTags: ["Magic Burst", "Heavy CC"],
      heroes: starterHeroes,
      items: starterItems
    });

    expect(result.build.items.map((item) => item.item.id)).toContain("athenas-shield");
    expect(result.build.items.map((item) => item.item.id)).toContain("tough-boots");
  });
});
