import Foundation
import SwiftData

@Model
final class EducationRecord {
    @Attribute(.unique) var id: UUID
    var levelRaw: String
    var degreeName: String
    var branchOrSubject: String
    var institution: String
    var graduationStatusRaw: String
    var currentYearOrSemester: String
    var expectedGraduationMonth: Int?
    var expectedGraduationYear: Int?
    var completionMonth: Int?
    var completionYear: Int?
    var percentageOrCGPA: String
    var isPrimary: Bool
    var createdAt: Date

    var profile: UserProfile?

    init(
        id: UUID = UUID(),
        level: QualificationLevel = .undergraduate,
        degreeName: String = "",
        branchOrSubject: String = "",
        institution: String = "",
        graduationStatus: GraduationStatus = .completed,
        currentYearOrSemester: String = "",
        expectedGraduationMonth: Int? = nil,
        expectedGraduationYear: Int? = nil,
        completionMonth: Int? = nil,
        completionYear: Int? = nil,
        percentageOrCGPA: String = "",
        isPrimary: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.levelRaw = level.rawValue
        self.degreeName = degreeName
        self.branchOrSubject = branchOrSubject
        self.institution = institution
        self.graduationStatusRaw = graduationStatus.rawValue
        self.currentYearOrSemester = currentYearOrSemester
        self.expectedGraduationMonth = expectedGraduationMonth
        self.expectedGraduationYear = expectedGraduationYear
        self.completionMonth = completionMonth
        self.completionYear = completionYear
        self.percentageOrCGPA = percentageOrCGPA
        self.isPrimary = isPrimary
        self.createdAt = createdAt
    }

    var level: QualificationLevel {
        get { QualificationLevel(rawValue: levelRaw) ?? .other }
        set { levelRaw = newValue.rawValue }
    }

    var graduationStatus: GraduationStatus {
        get { GraduationStatus(rawValue: graduationStatusRaw) ?? .completed }
        set { graduationStatusRaw = newValue.rawValue }
    }

    var formattedTitle: String {
        let trimmedDegree = degreeName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBranch = branchOrSubject.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedDegree.isEmpty && !trimmedBranch.isEmpty {
            return "\(trimmedDegree) — \(trimmedBranch)"
        } else if !trimmedDegree.isEmpty {
            return trimmedDegree
        } else {
            return level.rawValue
        }
    }

    var timelineLabel: String? {
        if graduationStatus == .completed || graduationStatus == .awaitingResults {
            guard let year = completionYear else { return nil }
            if let month = completionMonth, (1...12).contains(month) {
                return "\(DateFormatting.monthName(month)) \(year)"
            }
            return "\(year)"
        } else if graduationStatus == .currentlyStudying || graduationStatus == .finalYear {
            guard let year = expectedGraduationYear else { return nil }
            if let month = expectedGraduationMonth, (1...12).contains(month) {
                return "Expected \(DateFormatting.monthName(month)) \(year)"
            }
            return "Expected \(year)"
        }
        return nil
    }

    func makeSnapshot() -> EducationSnapshot {
        EducationSnapshot(
            id: id,
            level: level,
            degreeName: degreeName,
            branchOrSubject: branchOrSubject,
            institution: institution,
            graduationStatus: graduationStatus,
            currentYearOrSemester: currentYearOrSemester,
            expectedGraduationMonth: expectedGraduationMonth,
            expectedGraduationYear: expectedGraduationYear,
            completionMonth: completionMonth,
            completionYear: completionYear,
            percentageOrCGPA: percentageOrCGPA,
            isPrimary: isPrimary
        )
    }
}

struct EducationSnapshot: Sendable, Equatable, Identifiable {
    var id: UUID
    var level: QualificationLevel
    var degreeName: String
    var branchOrSubject: String
    var institution: String
    var graduationStatus: GraduationStatus
    var currentYearOrSemester: String
    var expectedGraduationMonth: Int?
    var expectedGraduationYear: Int?
    var completionMonth: Int?
    var completionYear: Int?
    var percentageOrCGPA: String
    var isPrimary: Bool
}
