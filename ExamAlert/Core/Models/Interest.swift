import Foundation
import SwiftData

@Model
final class Interest {
    @Attribute(.unique) var id: UUID
    var name: String
    var isCustom: Bool
    var createdAt: Date

    var profile: UserProfile?

    init(
        id: UUID = UUID(),
        name: String,
        isCustom: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.isCustom = isCustom
        self.createdAt = createdAt
    }
}
