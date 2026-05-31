import { StatusBar } from "expo-status-bar";
import * as ImagePicker from "expo-image-picker";
import { useMemo, useState } from "react";
import {
  Image,
  Pressable,
  SafeAreaView,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View
} from "react-native";
import {
  createRecommendation,
  starterHeroes,
  starterItems,
  starterSavedComps,
  type DraftState,
  type Hero,
  type Lane,
  type ThreatTag
} from "./src/advisor";

const lanes: Lane[] = ["Gold", "EXP", "Mid", "Roam", "Jungle"];
const tabs = ["Draft", "Items", "Meta", "Library"] as const;
const threats: ThreatTag[] = [
  "Heavy CC",
  "Magic Burst",
  "Physical Burst",
  "Sustain/Heal",
  "Shield Heavy",
  "Late Game",
  "Fed Carry"
];

type Tab = (typeof tabs)[number];

export default function App() {
  const [tab, setTab] = useState<Tab>("Draft");
  const [query, setQuery] = useState("");
  const [screenshotUri, setScreenshotUri] = useState<string | null>(null);
  const [draft, setDraft] = useState<DraftState>({
    lane: "Gold",
    enemyHeroIds: [],
    threatTags: []
  });

  const recommendation = useMemo(
    () =>
      createRecommendation({
        ...draft,
        heroes: starterHeroes,
        items: starterItems
      }),
    [draft]
  );

  const laneHeroes = useMemo(() => {
    const normalized = query.trim().toLowerCase();
    return starterHeroes.filter((hero) => {
      const laneMatch = hero.lanes.includes(draft.lane);
      const queryMatch = normalized.length === 0 || hero.name.toLowerCase().includes(normalized);
      return normalized.length > 0 ? queryMatch : laneMatch;
    });
  }, [draft.lane, query]);

  function setLane(lane: Lane) {
    setDraft((current) => ({ ...current, lane }));
  }

  function toggleEnemy(hero: Hero) {
    setDraft((current) => {
      const exists = current.enemyHeroIds.includes(hero.id);
      if (exists) {
        return { ...current, enemyHeroIds: current.enemyHeroIds.filter((id) => id !== hero.id) };
      }
      if (current.enemyHeroIds.length >= 5) return current;
      return { ...current, enemyHeroIds: [...current.enemyHeroIds, hero.id] };
    });
  }

  function toggleThreat(threat: ThreatTag) {
    setDraft((current) => {
      const exists = current.threatTags.includes(threat);
      return {
        ...current,
        threatTags: exists
          ? current.threatTags.filter((tag) => tag !== threat)
          : [...current.threatTags, threat]
      };
    });
  }

  async function importScreenshot() {
    const permission = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!permission.granted) return;
    const result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: ImagePicker.MediaTypeOptions.Images,
      quality: 0.8
    });
    if (!result.canceled) {
      setScreenshotUri(result.assets[0]?.uri ?? null);
    }
  }

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar style="light" />
      <View style={styles.app}>
        <View style={styles.header}>
          <Text style={styles.title}>MLBB Advisor</Text>
          <Text style={styles.subtitle}>Draft, builds, counters</Text>
        </View>

        <View style={styles.tabBar}>
          {tabs.map((item) => (
            <Pressable
              key={item}
              onPress={() => setTab(item)}
              style={[styles.tabButton, tab === item && styles.tabButtonActive]}
            >
              <Text style={[styles.tabText, tab === item && styles.tabTextActive]}>{item}</Text>
            </Pressable>
          ))}
        </View>

        <ScrollView contentContainerStyle={styles.content}>
          {tab === "Draft" && (
            <DraftScreen
              draft={draft}
              laneHeroes={laneHeroes}
              query={query}
              recommendation={recommendation}
              screenshotUri={screenshotUri}
              onApplyComp={(enemyHeroIds, threatTags) => setDraft((current) => ({ ...current, enemyHeroIds, threatTags }))}
              onImportScreenshot={importScreenshot}
              onQueryChange={setQuery}
              onSetLane={setLane}
              onToggleEnemy={toggleEnemy}
            />
          )}
          {tab === "Items" && (
            <ItemsScreen
              recommendation={recommendation}
              selectedThreats={draft.threatTags}
              onToggleThreat={toggleThreat}
            />
          )}
          {tab === "Meta" && <MetaScreen />}
          {tab === "Library" && <LibraryScreen />}
        </ScrollView>
      </View>
    </SafeAreaView>
  );
}

function DraftScreen(props: {
  draft: DraftState;
  laneHeroes: Hero[];
  query: string;
  recommendation: ReturnType<typeof createRecommendation>;
  screenshotUri: string | null;
  onApplyComp: (enemyHeroIds: string[], threatTags: ThreatTag[]) => void;
  onImportScreenshot: () => void;
  onQueryChange: (query: string) => void;
  onSetLane: (lane: Lane) => void;
  onToggleEnemy: (hero: Hero) => void;
}) {
  return (
    <View style={styles.stack}>
      <View style={styles.segmented}>
        {lanes.map((lane) => (
          <Pressable
            key={lane}
            onPress={() => props.onSetLane(lane)}
            style={[styles.segment, props.draft.lane === lane && styles.segmentActive]}
          >
            <Text style={[styles.segmentText, props.draft.lane === lane && styles.segmentTextActive]}>
              {lane}
            </Text>
          </Pressable>
        ))}
      </View>

      <View style={styles.horizontalWrap}>
        {starterSavedComps.map((comp) => (
          <Pressable
            key={comp.id}
            onPress={() => props.onApplyComp(comp.enemyHeroIds, comp.threatTags)}
            style={styles.chip}
          >
            <Text style={styles.chipText}>{comp.name}</Text>
          </Pressable>
        ))}
      </View>

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Enemy Team</Text>
        <View style={styles.horizontalWrap}>
          {props.draft.enemyHeroIds.length === 0 ? (
            <Text style={styles.muted}>Tap enemy heroes below.</Text>
          ) : (
            props.draft.enemyHeroIds.map((id) => {
              const hero = starterHeroes.find((item) => item.id === id);
              return (
                <View key={id} style={styles.enemyPill}>
                  <Text style={styles.enemyPillText}>{hero?.name ?? id}</Text>
                </View>
              );
            })
          )}
        </View>
      </View>

      <Pressable onPress={props.onImportScreenshot} style={styles.importButton}>
        <Text style={styles.importText}>Import Screenshot</Text>
      </Pressable>
      {props.screenshotUri ? (
        <View style={styles.card}>
          <Image source={{ uri: props.screenshotUri }} style={styles.screenshot} />
          <Text style={styles.muted}>
            Screenshot selected. Expo Go can import it now; OCR can be added with an EAS dev build or cloud OCR.
          </Text>
        </View>
      ) : null}

      <TextInput
        placeholder="Search heroes"
        placeholderTextColor="#718096"
        value={props.query}
        onChangeText={props.onQueryChange}
        style={styles.input}
      />

      <View style={styles.grid}>
        {props.laneHeroes.map((hero) => {
          const selected = props.draft.enemyHeroIds.includes(hero.id);
          return (
            <Pressable
              key={hero.id}
              onPress={() => props.onToggleEnemy(hero)}
              style={[styles.heroCard, selected && styles.heroCardSelected]}
            >
              <Text style={styles.heroName} numberOfLines={1}>{hero.name}</Text>
              <Text style={styles.heroMeta}>{hero.roles.join("/")}</Text>
              <Text style={styles.metaScore}>Meta {hero.metaScore}</Text>
            </Pressable>
          );
        })}
      </View>

      <RecommendationCard recommendation={props.recommendation} />
    </View>
  );
}

function RecommendationCard({ recommendation }: { recommendation: ReturnType<typeof createRecommendation> }) {
  return (
    <View style={styles.recommendation}>
      <Text style={styles.sectionTitle}>Best Pick</Text>
      <Text style={styles.bestPick}>{recommendation.bestPick.hero.name}</Text>
      <Text style={styles.reason}>{recommendation.bestPick.reason}</Text>
      <Text style={styles.sectionTitleSmall}>Alternatives</Text>
      {recommendation.alternatives.map((alt) => (
        <Text key={alt.id} style={styles.reason}>
          {alt.hero.name}: {alt.reason}
        </Text>
      ))}
    </View>
  );
}

function ItemsScreen(props: {
  recommendation: ReturnType<typeof createRecommendation>;
  selectedThreats: ThreatTag[];
  onToggleThreat: (threat: ThreatTag) => void;
}) {
  return (
    <View style={styles.stack}>
      <Text style={styles.sectionTitle}>Threat Flags</Text>
      <View style={styles.horizontalWrap}>
        {threats.map((threat) => {
          const selected = props.selectedThreats.includes(threat);
          return (
            <Pressable
              key={threat}
              onPress={() => props.onToggleThreat(threat)}
              style={[styles.threatChip, selected && styles.threatChipActive]}
            >
              <Text style={[styles.chipText, selected && styles.threatChipTextActive]}>{threat}</Text>
            </Pressable>
          );
        })}
      </View>

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Recommended Build</Text>
        <Text style={styles.reason}>Spell: {props.recommendation.build.spell}</Text>
        <Text style={styles.reason}>Emblem: {props.recommendation.build.emblem}</Text>
      </View>

      {props.recommendation.build.items.map((buildItem) => (
        <View key={buildItem.id} style={styles.card}>
          <Text style={styles.heroName}>{buildItem.item.name}</Text>
          <Text style={styles.reason}>{buildItem.reason}</Text>
          {buildItem.countersEnemyIds.length > 0 ? (
            <Text style={styles.counterText}>Counters: {buildItem.countersEnemyIds.join(", ")}</Text>
          ) : null}
        </View>
      ))}
    </View>
  );
}

function MetaScreen() {
  const sortedHeroes = [...starterHeroes].sort((a, b) => b.metaScore - a.metaScore);
  return (
    <View style={styles.stack}>
      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Meta Source</Text>
        <Text style={styles.reason}>
          Starter data is bundled for offline use. Public-data refresh adapters can be added for official MLBB pages and permitted public stats sources.
        </Text>
      </View>
      {sortedHeroes.map((hero) => (
        <View key={hero.id} style={styles.metaRow}>
          <View>
            <Text style={styles.heroName}>{hero.name}</Text>
            <Text style={styles.heroMeta}>{hero.lanes.join(" / ")}</Text>
          </View>
          <Text style={styles.metaScoreLarge}>{hero.metaScore}</Text>
        </View>
      ))}
    </View>
  );
}

function LibraryScreen() {
  return (
    <View style={styles.stack}>
      <Text style={styles.sectionTitle}>Heroes</Text>
      {starterHeroes.map((hero) => (
        <View key={hero.id} style={styles.card}>
          <Text style={styles.heroName}>{hero.name}</Text>
          <Text style={styles.reason}>{hero.roles.join(" / ")} - {hero.lanes.join(", ")}</Text>
          <Text style={styles.heroMeta}>Counters: {hero.counters.join(", ") || "None listed"}</Text>
        </View>
      ))}
      <Text style={styles.sectionTitle}>Items</Text>
      {starterItems.map((item) => (
        <View key={item.id} style={styles.card}>
          <Text style={styles.heroName}>{item.name}</Text>
          <Text style={styles.reason}>{item.purpose}</Text>
        </View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: "#07111f"
  },
  app: {
    flex: 1,
    backgroundColor: "#07111f"
  },
  header: {
    paddingHorizontal: 16,
    paddingTop: 14,
    paddingBottom: 10
  },
  title: {
    color: "#eef6ff",
    fontSize: 28,
    fontWeight: "800"
  },
  subtitle: {
    color: "#8ea4bf",
    marginTop: 2
  },
  tabBar: {
    flexDirection: "row",
    paddingHorizontal: 10,
    gap: 8,
    paddingBottom: 8
  },
  tabButton: {
    flex: 1,
    paddingVertical: 9,
    alignItems: "center",
    borderRadius: 8,
    backgroundColor: "#101d31"
  },
  tabButtonActive: {
    backgroundColor: "#11b5d8"
  },
  tabText: {
    color: "#9eb1c7",
    fontWeight: "700",
    fontSize: 12
  },
  tabTextActive: {
    color: "#02131b"
  },
  content: {
    padding: 14,
    paddingBottom: 32
  },
  stack: {
    gap: 12
  },
  segmented: {
    flexDirection: "row",
    backgroundColor: "#0d1a2b",
    borderRadius: 8,
    padding: 4,
    gap: 4
  },
  segment: {
    flex: 1,
    paddingVertical: 9,
    alignItems: "center",
    borderRadius: 6
  },
  segmentActive: {
    backgroundColor: "#263b58"
  },
  segmentText: {
    color: "#91a4ba",
    fontSize: 12,
    fontWeight: "700"
  },
  segmentTextActive: {
    color: "#f3fbff"
  },
  card: {
    borderRadius: 8,
    backgroundColor: "#101d31",
    padding: 12,
    gap: 6
  },
  sectionTitle: {
    color: "#eef6ff",
    fontSize: 16,
    fontWeight: "800"
  },
  sectionTitleSmall: {
    color: "#eef6ff",
    fontSize: 13,
    fontWeight: "800",
    marginTop: 6
  },
  muted: {
    color: "#8ea4bf"
  },
  horizontalWrap: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: 8
  },
  chip: {
    backgroundColor: "#192940",
    borderRadius: 999,
    paddingHorizontal: 12,
    paddingVertical: 8
  },
  chipText: {
    color: "#dcecff",
    fontWeight: "700",
    fontSize: 12
  },
  enemyPill: {
    backgroundColor: "rgba(255, 91, 91, 0.2)",
    borderRadius: 999,
    paddingHorizontal: 10,
    paddingVertical: 6
  },
  enemyPillText: {
    color: "#ffb2b2",
    fontWeight: "800",
    fontSize: 12
  },
  importButton: {
    backgroundColor: "#11b5d8",
    borderRadius: 8,
    paddingVertical: 12,
    alignItems: "center"
  },
  importText: {
    color: "#02131b",
    fontWeight: "900"
  },
  screenshot: {
    width: "100%",
    height: 150,
    borderRadius: 8,
    backgroundColor: "#07111f"
  },
  input: {
    backgroundColor: "#101d31",
    color: "#eef6ff",
    borderRadius: 8,
    paddingHorizontal: 12,
    paddingVertical: 11,
    borderWidth: 1,
    borderColor: "#233550"
  },
  grid: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: 10
  },
  heroCard: {
    width: "31%",
    minWidth: 98,
    borderRadius: 8,
    padding: 10,
    backgroundColor: "#101d31",
    borderWidth: 1,
    borderColor: "#1c2e48",
    gap: 3
  },
  heroCardSelected: {
    borderColor: "#ff6b6b",
    backgroundColor: "rgba(255, 107, 107, 0.14)"
  },
  heroName: {
    color: "#f1f7ff",
    fontSize: 15,
    fontWeight: "800"
  },
  heroMeta: {
    color: "#8ea4bf",
    fontSize: 11
  },
  metaScore: {
    color: "#43d9ff",
    fontSize: 11,
    fontWeight: "700"
  },
  recommendation: {
    backgroundColor: "rgba(17, 181, 216, 0.12)",
    borderRadius: 8,
    padding: 14,
    gap: 6,
    borderWidth: 1,
    borderColor: "rgba(67, 217, 255, 0.2)"
  },
  bestPick: {
    color: "#f1f7ff",
    fontSize: 24,
    fontWeight: "900"
  },
  reason: {
    color: "#b9c7d7",
    lineHeight: 19
  },
  threatChip: {
    backgroundColor: "#101d31",
    borderRadius: 999,
    paddingHorizontal: 12,
    paddingVertical: 9,
    borderWidth: 1,
    borderColor: "#223552"
  },
  threatChipActive: {
    backgroundColor: "#11b5d8",
    borderColor: "#11b5d8"
  },
  threatChipTextActive: {
    color: "#02131b"
  },
  counterText: {
    color: "#ffcf7a",
    fontSize: 12,
    fontWeight: "700"
  },
  metaRow: {
    backgroundColor: "#101d31",
    borderRadius: 8,
    padding: 12,
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center"
  },
  metaScoreLarge: {
    color: "#43d9ff",
    fontWeight: "900",
    fontSize: 18
  }
});
