import Foundation
import SwiftData

@Model
final class RecruitmentEvent {
    @Attribute(.unique) var id: UUID
    var title: String
    var eventTypeRaw: String
    var date: Date
    var isAllDay: Bool
    var location: String
    var notes: String
    var reminderEnabled: Bool
    var reminderIdentifier: String?
    var isCustom: Bool
    var linkedOpportunityID: UUID?
    var linkedOpportunityTitle: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        eventType: RecruitmentEventType = .custom,
        date: Date,
        isAllDay: Bool = true,
        location: String = "",
        notes: String = "",
        reminderEnabled: Bool = false,
        reminderIdentifier: String? = nil,
        isCustom: Bool = true,
        linkedOpportunityID: UUID? = nil,
        linkedOpportunityTitle: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.eventTypeRaw = eventType.rawValue
        self.date = date
        self.isAllDay = isAllDay
        self.location = location
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderIdentifier = reminderIdentifier
        self.isCustom = isCustom
        self.linkedOpportunityID = linkedOpportunityID
        self.linkedOpportunityTitle = linkedOpportunityTitle
        self.createdAt = createdAt
    }

    var eventType: RecruitmentEventType {
        get { RecruitmentEventType(rawValue: eventTypeRaw) ?? .custom }
        set { eventTypeRaw = newValue.rawValue }
    }
}
