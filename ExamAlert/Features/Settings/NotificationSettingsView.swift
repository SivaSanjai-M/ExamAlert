import SwiftUI
import SwiftData

struct NotificationSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var notificationManager: NotificationManager
    @Query(sort: \NotificationPreference.typeRaw, order: .forward) private var preferences: [NotificationPreference]
    @State private var testAlertMessage: String?

    var body: some View {
        List {
            Section {
                HStack {
                    Label("System Permission", systemImage: "bell.fill")
                    Spacer()
                    Text(statusText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(statusColor)
                }
                if notificationManager.authorizationStatus == .notDetermined {
                    Button("Enable Notifications") {
                        Task { await notificationManager.requestAuthorization() }
                    }
                    .fontWeight(.semibold)
                } else if notificationManager.authorizationStatus == .denied {
                    Text("Notifications are disabled in iOS Settings. Open Settings → ExamAlert → Notifications to enable them.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Button {
                        Task {
                            let ok = await notificationManager.scheduleTestNotification(delaySeconds: 5)
                            testAlertMessage = ok
                                ? "Test alert scheduled! You will see a banner in 5 seconds."
                                : "Could not schedule test alert. Check notification permissions."
                        }
                    } label: {
                        Label("Send Test Alert (in 5 seconds)", systemImage: "bell.and.waves.left.and.right.fill")
                    }
                    .fontWeight(.semibold)
                }
                if let testAlertMessage {
                    Text(testAlertMessage)
                        .font(.caption)
                        .foregroundStyle(AppPalette.primary)
                }
            }

            Section("Reminder Types") {
                ForEach(ReminderType.allCases) { type in
                    let binding = bindingFor(type: type)
                    Toggle(isOn: binding) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label(type.displayName, systemImage: type.systemImage)
                                .font(.subheadline.weight(.medium))
                            Text(type.descriptionText)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section {
                Text("Reminders are scheduled locally on your device using UserNotifications with duplicate prevention. iOS manages background refresh timing on a best-effort basis.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await notificationManager.refreshAuthorizationStatus()
        }
    }

    private var statusText: String {
        switch notificationManager.authorizationStatus {
        case .authorized: "Allowed"
        case .provisional: "Provisional"
        case .ephemeral: "Ephemeral"
        case .denied: "Denied"
        case .notDetermined: "Not Set"
        @unknown default: "Unknown"
        }
    }

    private var statusColor: Color {
        switch notificationManager.authorizationStatus {
        case .authorized, .provisional, .ephemeral: AppPalette.matchStrong
        case .denied: .red
        default: .secondary
        }
    }

    private func bindingFor(type: ReminderType) -> Binding<Bool> {
        Binding(
            get: {
                preferences.first(where: { $0.type == type })?.isEnabled ?? true
            },
            set: { newValue in
                if let existing = preferences.first(where: { $0.type == type }) {
                    existing.isEnabled = newValue
                    existing.updatedAt = Date()
                } else {
                    let pref = NotificationPreference(type: type, isEnabled: newValue)
                    modelContext.insert(pref)
                }
                try? modelContext.save()
            }
        )
    }
}
