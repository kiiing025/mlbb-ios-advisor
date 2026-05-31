import SwiftUI

struct DraftView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""

    private var filteredHeroes: [Hero] {
        let heroes = store.heroes.filter { $0.lanes.contains(store.draft.lane) || query.isEmpty == false }
        guard query.isEmpty == false else { return heroes }
        return heroes.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Lane", selection: Binding(get: { store.draft.lane }, set: store.setLane)) {
                        ForEach(Lane.allCases) { lane in
                            Text(lane.rawValue).tag(lane)
                        }
                    }
                    .pickerStyle(.segmented)

                    savedCompRow
                    selectedEnemyRow
                    heroSearch
                    recommendationPanel
                }
                .padding()
            }
            .navigationTitle("Draft Advisor")
            .toolbar {
                NavigationLink(destination: ScreenshotImportView()) {
                    Label("Import", systemImage: "photo.badge.magnifyingglass")
                }
            }
        }
    }

    private var savedCompRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(store.savedComps) { comp in
                    Button(comp.name) { store.apply(comp) }
                        .buttonStyle(.bordered)
                }
            }
        }
    }

    private var selectedEnemyRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Enemy Team").font(.headline)
            HStack {
                ForEach(store.draft.enemyHeroIds, id: \.self) { id in
                    if let hero = store.heroes.first(where: { $0.id == id }) {
                        Text(hero.name)
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.red.opacity(0.2), in: Capsule())
                    }
                }
                if store.draft.enemyHeroIds.isEmpty {
                    Text("Tap enemy heroes below").foregroundStyle(.secondary)
                }
            }
        }
    }

    private var heroSearch: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Search heroes", text: $query)
                .textFieldStyle(.roundedBorder)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                ForEach(filteredHeroes) { hero in
                    Button {
                        store.toggleEnemy(hero)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hero.name).font(.headline).lineLimit(1)
                            Text(hero.roles.map(\.rawValue).joined(separator: "/"))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(format: "Meta %.0f", hero.metaScore))
                                .font(.caption2)
                                .foregroundStyle(.cyan)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(
                            store.draft.enemyHeroIds.contains(hero.id) ? .red.opacity(0.18) : .gray.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 8)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var recommendationPanel: some View {
        let recommendation = store.recommendation
        return VStack(alignment: .leading, spacing: 10) {
            Text("Best Pick").font(.headline)
            Text(recommendation.bestPick.hero.name).font(.title2.bold())
            Text(recommendation.bestPick.reason).font(.subheadline).foregroundStyle(.secondary)

            Text("Alternatives").font(.subheadline.bold())
            ForEach(recommendation.alternatives) { alt in
                Text("\(alt.hero.name): \(alt.reason)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}
