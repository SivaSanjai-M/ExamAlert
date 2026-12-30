import SwiftUI
import SwiftData

struct AddEventSheet: View {
    let defaultDate: Date
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var notificationManager: NotificationManager

    @State private var title = ""
    @State private var eventType: RecruitmentEventType = .examination
    @State private var eventDate: Date
    @State private var location = ""
    @State private var notes = ""
    @State private var enableReminder = true

    init(defaultDate: Date) {
        self.defaultDate = defaultDate
        _eventDate = State(initialValue: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: defaultDate) ?? defaultDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Event Details") {
                    TextField("Event title (e.g., SSC Tier-I Exam)", text: $title)
                    Picker("Event Type", selection: $eventType) {
                        ForEach(RecruitmentEventType.allCases) { type in
                            Label(type.rawValue, systemImage: type.systemImage).tag(type)
                        }
                    }
                    DatePicker("Date & Time", selection: $eventDate)
                    TextField("Location / Venue (optional)", text: $location)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("Reminder") {
                    Toggle("Schedule Local Reminder", isOn: $enableReminder)
                }
            }
            .navigationTitle("Add Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        Task {
                            await saveEvent()
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func saveEvent() async {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let eventID = UUID()
        var reminderID: String?

        if enableReminder {
            await notificationManager.refreshAuthorizationStatus()
            let allowed: Bool
            if notificationManager.authorizationStatus == .notDetermined {
                allowed = await notificationManager.requestAuthorization()
            } else {
                allowed = notificationManager.authorizationStatus == .authorized
                    || notificationManager.authorizationStatus == .provisional
            }
            if allowed {
                reminderID = await notificationManager.scheduleEventReminder(
                    eventID: eventID,
                    title: cleanTitle,
                    type: eventType,
                    date: eventDate,
                    opportunityID: nil
                )
            }
        }

        let event = RecruitmentEvent(
            id: eventID,
            title: cleanTitle,
            eventType: eventType,
            date: eventDate,
            isAllDay: false,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            reminderEnabled: reminderID != nil,
            reminderIdentifier: reminderID,
            isCustom: true
        )
        modelContext.insert(event)
        try? modelContext.save()
    }
}
