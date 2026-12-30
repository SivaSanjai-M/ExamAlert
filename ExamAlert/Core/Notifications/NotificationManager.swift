import Foundation
import UserNotifications

struct ReminderRequestSpec: Sendable, Equatable {
    let identifier: String
    let title: String
    let body: String
    let fireDate: Date
    let opportunityID: UUID?
    let reminderType: ReminderType
}

enum NotificationPlanner {
    static func identifier(for opportunityID: UUID, type: ReminderType) -> String {
        "examalert.\(opportunityID.uuidString).\(type.rawValue)"
    }

    static func eventIdentifier(for eventID: UUID) -> String {
        "examalert.event.\(eventID.uuidString)"
    }

    /// Computes deduplicated local notification specs for an opportunity using enabled reminder preferences.
    static func planOpportunityReminders(
        opportunityID: UUID,
        title: String,
        organisation: String,
        applicationStartDate: Date?,
        applicationEndDate: Date?,
        examinationDate: Date?,
        enabledTypes: Set<ReminderType>,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [ReminderRequestSpec] {
        var specs: [ReminderRequestSpec] = []

        func scheduleAtMorning(of targetDate: Date, offsetDays: Int, type: ReminderType, body: String) {
            guard enabledTypes.contains(type) else { return }
            guard let shifted = calendar.date(byAdding: .day, value: offsetDays, to: targetDate) else { return }
            var components = calendar.dateComponents([.year, .month, .day], from: shifted)
            components.hour = 9
            components.minute = 0
            guard let fireDate = calendar.date(from: components), fireDate > now else { return }
            specs.append(ReminderRequestSpec(
                identifier: identifier(for: opportunityID, type: type),
                title: "\(organisation) — \(type.displayName)",
                body: body,
                fireDate: fireDate,
                opportunityID: opportunityID,
                reminderType: type
            ))
        }

        if let start = applicationStartDate {
            scheduleAtMorning(
                of: start,
                offsetDays: 0,
                type: .applicationOpening,
                body: "Applications open today for \(title)."
            )
        }

        if let end = applicationEndDate {
            scheduleAtMorning(
                of: end,
                offsetDays: -7,
                type: .sevenDaysBeforeDeadline,
                body: "7 days left to apply for \(title)."
            )
            scheduleAtMorning(
                of: end,
                offsetDays: -3,
                type: .threeDaysBeforeDeadline,
                body: "3 days left to apply for \(title). Double-check required documents."
            )
            scheduleAtMorning(
                of: end,
                offsetDays: -1,
                type: .oneDayBeforeDeadline,
                body: "Tomorrow is the closing date for \(title)."
            )
        }

        if let exam = examinationDate {
            scheduleAtMorning(
                of: exam,
                offsetDays: -3,
                type: .examinationApproaching,
                body: "\(title) examination is in 3 days. Verify admit card and venue."
            )
        }

        return specs
    }
}

@MainActor
final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published var pendingOpenOpportunityID: UUID?

    private override init() {
        super.init()
    }

    func configure() {
        UNUserNotificationCenter.current().delegate = self
        Task { await refreshAuthorizationStatus() }
    }

    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            await refreshAuthorizationStatus()
            return granted
        } catch {
            return false
        }
    }

    /// Replaces pending reminders for a specific opportunity to prevent duplicates.
    func scheduleReminders(
        for opportunity: Opportunity,
        enabledTypes: Set<ReminderType>
    ) async -> Int {
        let center = UNUserNotificationCenter.current()
        let idsToRemove = ReminderType.allCases.map {
            NotificationPlanner.identifier(for: opportunity.id, type: $0)
        }
        center.removePendingNotificationRequests(withIdentifiers: idsToRemove)

        let specs = NotificationPlanner.planOpportunityReminders(
            opportunityID: opportunity.id,
            title: opportunity.title,
            organisation: opportunity.organisation,
            applicationStartDate: opportunity.applicationStartDate,
            applicationEndDate: opportunity.applicationEndDate,
            examinationDate: opportunity.examinationDate,
            enabledTypes: enabledTypes
        )

        var scheduledCount = 0
        for spec in specs {
            if await enqueue(spec, center: center) {
                scheduledCount += 1
            }
        }
        return scheduledCount
    }

    func removeReminders(for opportunityID: UUID) {
        let ids = ReminderType.allCases.map {
            NotificationPlanner.identifier(for: opportunityID, type: $0)
        }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    func removeAllPendingReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    /// Fires a real local iOS notification after `delaySeconds` so users can confirm alerts work.
    func scheduleTestNotification(delaySeconds: TimeInterval = 5, opportunityID: UUID? = nil) async -> Bool {
        let content = UNMutableNotificationContent()
        content.title = "ExamAlert Test Alert"
        content.body = "Local notifications are working! Deadline and exam reminders will appear here."
        content.sound = .default
        if let opportunityID {
            content.userInfo = ["opportunityID": opportunityID.uuidString]
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, delaySeconds), repeats: false)
        let request = UNNotificationRequest(
            identifier: "examalert.test.notification",
            content: content,
            trigger: trigger
        )
        do {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["examalert.test.notification"])
            try await UNUserNotificationCenter.current().add(request)
            return true
        } catch {
            return false
        }
    }

    func scheduleEventReminder(eventID: UUID, title: String, type: RecruitmentEventType, date: Date, opportunityID: UUID?) async -> String? {
        let identifier = NotificationPlanner.eventIdentifier(for: eventID)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let fireDate = date
        if fireDate <= Date() {
            return nil
        }
        let content = UNMutableNotificationContent()
        content.title = type.rawValue
        content.body = title
        content.sound = .default
        if let opportunityID {
            content.userInfo = ["opportunityID": opportunityID.uuidString]
        }

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        do {
            try await center.add(request)
            return identifier
        } catch {
            return nil
        }
    }

    func removeEventReminder(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    private func enqueue(_ spec: ReminderRequestSpec, center: UNUserNotificationCenter) async -> Bool {
        let content = UNMutableNotificationContent()
        content.title = spec.title
        content.body = spec.body
        content.sound = .default
        var userInfo: [String: String] = ["reminderType": spec.reminderType.rawValue]
        if let opportunityID = spec.opportunityID {
            userInfo["opportunityID"] = opportunityID.uuidString
        }
        content.userInfo = userInfo

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: spec.fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: spec.identifier, content: content, trigger: trigger)
        do {
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let rawID = response.notification.request.content.userInfo["opportunityID"] as? String
        if let rawID, let uuid = UUID(uuidString: rawID) {
            await MainActor.run {
                self.pendingOpenOpportunityID = uuid
            }
        }
    }
}
