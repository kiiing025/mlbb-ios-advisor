import SwiftUI

struct MetaView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            List {
                Section("Current Meta") {
                    ForEach(store.heroes.sorted { $0.metaScore > $1.metaScore }) { hero in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(hero.name).font(.headline)
                                Text(hero.lanes.map(\.rawValue).joined(separator: " / "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(String(format: "%.0f", hero.metaScore))
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(.cyan)
                        }
                    }
                }

                Section("Data") {
                    Text("Sources: official MLBB public hero pages, permitted public MLBB stats pages, and local curated patch rules.")
                    Text("Last refresh: \(store.lastMetaRefresh.map { $0.formatted(date: .abbreviated, time: .shortened) } ?? "Bundled starter data")")
                }
            }
            .navigationTitle("Meta")
        }
    }
}
