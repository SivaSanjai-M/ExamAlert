import Foundation
import SwiftData

@Model
final class EligibilityAssessment {
    @Attribute(.unique) var id: UUID
    var statusRaw: String
    var summary: String
    var reasons: [String]
    var caveats: [String]
    var manualVerificationItems: [String]
    var evaluatedProfileUpdatedAt: Date?
    var evaluatedAt: Date

    var opportunity: Opportunity?

    init(
        id: UUID = UUID(),
        status: EligibilityMatchStatus,
        summary: String,
        reasons: [String] = [],
        caveats: [String] = [],
        manualVerificationItems: [String] = [],
        evaluatedProfileUpdatedAt: Date? = nil,
        evaluatedAt: Date = Date()
    ) {
        self.id = id
        self.statusRaw = status.rawValue
        self.summary = summary
        self.reasons = reasons
        self.caveats = caveats
        self.manualVerificationItems = manualVerificationItems
        self.evaluatedProfileUpdatedAt = evaluatedProfileUpdatedAt
        self.evaluatedAt = evaluatedAt
    }

    var status: EligibilityMatchStatus {
        get { EligibilityMatchStatus(rawValue: statusRaw) ?? .insufficientInformation }
        set { statusRaw = newValue.rawValue }
    }
}

struct EligibilityEvaluationResult: Sendable, Equatable {
    var status: EligibilityMatchStatus
    var summary: String
    var checks: [EligibilityCheckItem]
    var caveats: [String]
    var manualVerificationItems: [String]

    var reasons: [String] {
        checks.map(\.explanation)
    }
}

struct EligibilityCheckItem: Sendable, Equatable, Identifiable {
    enum Outcome: String, Sendable {
        case met
        case notMet
        case conditional
        case needsVerification

        var systemImage: String {
            switch self {
            case .met: "checkmark.circle.fill"
            case .notMet: "xmark.circle.fill"
            case .conditional: "exclamationmark.triangle.fill"
            case .needsVerification: "questionmark.circle.fill"
            }
        }
    }

    var id: String { criterion }
    var criterion: String
    var outcome: Outcome
    var explanation: String
}
