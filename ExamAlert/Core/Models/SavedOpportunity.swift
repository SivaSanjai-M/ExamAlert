import Foundation
import SwiftData

@Model
final class SavedOpportunity {
    @Attribute(.unique) var id: UUID
    var savedAt: Date
    var personalNote: String

    var opportunity: Opportunity?

    init(
        id: UUID = UUID(),
        savedAt: Date = Date(),
        personalNote: String = ""
    ) {
        self.id = id
        self.savedAt = savedAt
        self.personalNote = personalNote
    }
}
