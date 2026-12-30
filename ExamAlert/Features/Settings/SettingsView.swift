import SwiftUI
import SwiftData

struct SettingsView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext
    @State private var showDeleteConfirm = false
    @State private var deleteError: String?
    @State private var demoStatusMessage: String?

    var body: some View {
        List {
            Section("Alerts & Sync") {
                NavigationLink {
                    NotificationSettingsView()
                } label: {
                    Label("Notification Preferences", systemImage: "bell.badge.fill")
                }

                NavigationLink {
                    OfficialPortalsView()
                } label: {
                    Label("Official Sources & Feeds", systemImage: "globe.asia.australia.fill")
                }
            }

            Section {
                Button {
                    let result = SampleDataSeeder.loadDemoData(context: modelContext, profile: profile)
                    if result.opportunities > 0 {
                        demoStatusMessage = "Loaded \(result.opportunities) [DEMO] items, \(result.applications) tracked apps, and \(result.events) events."
                    } else {
                        demoStatusMessage = "Demo data is already loaded."
                    }
                } label: {
                    Label("Load Clearly Labeled Demo Data", systemImage: "sparkles.rectangle.stack.fill")
                }

                Button(role: .destructive) {
                    SampleDataSeeder.clearDemoData(context: modelContext)
                    demoStatusMessage = "Demo data removed."
                } label: {
                    Label("Clear Demo Data Only", systemImage: "eraser.fill")
                }

                if let demoStatusMessage {
                    Text(demoStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Testing & Preview")
            } footer: {
                Text("Demo items are prefixed with [DEMO] and are NOT real vacancies. Use them to preview eligibility matching, charts, calendar dots, and deadline alerts.")
            }

            Section("About & Legal") {
                NavigationLink {
                    PrivacyAndSourcesView()
                } label: {
                    Label("Privacy, Disclaimer & Limitations", systemImage: "hand.raised.fill")
                }

                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("Delete All Local Data", systemImage: "trash.fill")
                }
            } footer: {
                Text("Clears your profile, saved opportunities, tracked applications, and custom calendar events from this device.")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete all ExamAlert data on this iPhone?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Everything", role: .destructive) {
                do {
                    NotificationManager.shared.removeAllPendingReminders()
                    removeStoredPDFs()
                    try PersistenceController.deleteAllUserData(context: modelContext)
                } catch {
                    deleteError = error.localizedDescription
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Could Not Delete Data", isPresented: Binding(
            get: { deleteError != nil },
            set: { if !$0 { deleteError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
    }

    private func removeStoredPDFs() {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let folder = docs.appendingPathComponent("Notifications", isDirectory: true)
        try? FileManager.default.removeItem(at: folder)
    }
}
