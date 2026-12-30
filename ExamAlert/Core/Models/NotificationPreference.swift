import Foundation
import SwiftData

@Model
final class NotificationPreference {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var typeRaw: String
    var isEnabled: Bool
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        type: ReminderType,
        isEnabled: Bool = true,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.typeRaw = type.rawValue
        self.isEnabled = isEnabled
        self.updatedAt = updatedAt
    }

    var type: ReminderType {
        get { ReminderType(rawValue: typeRaw) ?? .threeDaysBeforeDeadline }
        set { typeRaw = newValue.rawValue }
    }
}
