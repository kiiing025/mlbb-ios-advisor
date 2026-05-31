import SwiftUI

struct ItemsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    threatPicker
                    buildPanel
                }
                .padding()
            }
            .navigationTitle("Items")
        }
    }

    private var threatPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Threats").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 138), spacing: 8)], spacing: 8) {
                ForEach(ThreatTag.allCases) { threat in
                    Button {
                        store.toggleThreat(threat)
                    } label: {
                        Label(
                            threat.rawValue,
                            systemImage: store.draft.threatTags.contains(threat) ? "checkmark.circle.fill" : "circle"
                        )
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private var buildPanel: some View {
        let build = store.recommendation.build
        return VStack(alignment: .leading, spacing: 10) {
            Text("Recommended Build").font(.headline)
            Text("Spell: \(build.spell)").font(.subheadline)
            Text("Emblem: \(build.emblem)").font(.subheadline).foregroundStyle(.secondary)

            ForEach(build.items) { buildItem in
                VStack(alignment: .leading, spacing: 4) {
                    Text(buildItem.item.name).font(.headline)
                    Text(buildItem.reason).font(.caption).foregroundStyle(.secondary)
                    if buildItem.countersEnemyIds.isEmpty == false {
                        Text("Counters: \(buildItem.countersEnemyIds.joined(separator: ", "))")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}
