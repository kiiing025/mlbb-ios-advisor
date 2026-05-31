import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            List {
                Section("Heroes") {
                    ForEach(store.heroes) { hero in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hero.name).font(.headline)
                            Text(hero.roles.map(\.rawValue).joined(separator: " / "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("Lanes: \(hero.lanes.map(\.rawValue).joined(separator: ", "))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Items") {
                    ForEach(store.items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name).font(.headline)
                            Text(item.purpose).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Saved Comps") {
                    ForEach(store.savedComps) { comp in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(comp.name).font(.headline)
                            Text(comp.threatTags.map(\.rawValue).joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Library")
        }
    }
}
