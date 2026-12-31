import ServiceManagement
import SwiftUI

private typealias LocalState<Value> = SwiftUI.State<Value>

struct SavedConfiguration: Codable, Identifiable {
    let id: UUID
    let name: String
    let settings: Settings
    let accent: Int
}

struct Configurations: View {
    @ObservedObject var light: Lighting
    @Binding var accent: Int
    let defaultAccent: Int
    @AppStorage("configurations") private var data = Data()
    @LocalState private var name = ""
    @LocalState private var pendingDelete: SavedConfiguration?

    private var saved: [SavedConfiguration] {
        (try? JSONDecoder().decode([SavedConfiguration].self, from: data)) ?? []
    }

    private var title: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        let entries = saved
        VStack(spacing: 8) {
            HStack {
                TextField("Configuration name", text: $name)
                Button("Save") {
                    let entry = SavedConfiguration(id: UUID(), name: title, settings: light.settings, accent: accent)
                    store([entry] + entries)
                    name = ""
                }.disabled(title.isEmpty || entries.contains { $0.name.localizedCaseInsensitiveCompare(title) == .orderedSame })
            }
            if entries.isEmpty {
                Text("No saved configurations").foregroundStyle(.secondary).frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack {
                        ForEach(entries) { entry in
                            HStack {
                                Text(entry.name).lineLimit(1).help(entry.name)
                                Spacer()
                                Button("Apply") {
                                    light.settings = entry.settings
                                    accent = entry.accent
                                }
                                Button { pendingDelete = entry } label: { Image(systemName: "trash") }
                                    .accessibilityLabel("Delete \(entry.name)")
                            }
                        }
                    }
                }
            }
            Button("Restore defaults") {
                light.settings = Settings()
                accent = defaultAccent
            }
        }
        .alert(item: $pendingDelete) { entry in
            Alert(title: Text("Delete \(entry.name)?"), primaryButton: .destructive(Text("Delete")) {
                store(entries.filter { $0.id != entry.id })
            }, secondaryButton: .cancel())
        }
    }

    private func store(_ entries: [SavedConfiguration]) {
        if let encoded = try? JSONEncoder().encode(entries) { data = encoded }
    }
}

struct LoginToggle: View {
    @LocalState private var status = SMAppService.mainApp.status
    @LocalState private var failure: String?

    var body: some View {
        HStack {
            Toggle("Start at login", isOn: Binding(get: {
                status == .enabled || status == .requiresApproval
            }, set: { enabled in
                do {
                    if enabled { try SMAppService.mainApp.register() }
                    else { try SMAppService.mainApp.unregister() }
                } catch { failure = error.localizedDescription }
                status = SMAppService.mainApp.status
            }))
            if status == .requiresApproval {
                Button("Approve in Settings") { SMAppService.openSystemSettingsLoginItems() }
            }
            Spacer()
        }
        .onAppear { status = SMAppService.mainApp.status }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            status = SMAppService.mainApp.status
        }
        .alert("Could not update login item", isPresented: Binding(get: { failure != nil }, set: { _ in failure = nil })) {
            Button("OK") { failure = nil }
        } message: { Text(failure ?? "") }
    }
}
