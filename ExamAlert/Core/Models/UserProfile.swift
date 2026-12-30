import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var fullName: String
    var dateOfBirth: Date?
    var genderRaw: String
    var state: String
    var district: String
    var domicileState: String
    var reservationCategory: String

    // Education shortcut / primary highest qualification
    var highestQualificationRaw: String

    // Preferred Opportunities (Step 4)
    var primarySectorPreferences: [String]
    var secondarySectorPreferences: [String]
    var preferredOrganisations: [String]

    // Job Preferences (Step 5)
    var preferredJobDomains: [String]
    var roleFocusRaw: String
    var employmentTypeRaw: String
    var sectorPreferenceRaw: String
    var preferredStates: [String]
    var willingToRelocate: Bool
    var preferredMinQualificationRaw: String?
    var expectedSalaryMinAnnual: Int?
    var expectedSalaryMaxAnnual: Int?

    // Lifecycle
    var hasCompletedOnboarding: Bool
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \EducationRecord.profile)
    var educationRecords: [EducationRecord]

    @Relationship(deleteRule: .cascade, inverse: \Skill.profile)
    var skills: [Skill]

    @Relationship(deleteRule: .cascade, inverse: \Interest.profile)
    var interests: [Interest]

    init(
        id: UUID = UUID(),
        fullName: String = "",
        dateOfBirth: Date? = nil,
        gender: GenderOption = .preferNotToSay,
        state: String = "",
        district: String = "",
        domicileState: String = "",
        reservationCategory: String = "",
        highestQualification: QualificationLevel = .undergraduate,
        primarySectorPreferences: [String] = [],
        secondarySectorPreferences: [String] = [],
        preferredOrganisations: [String] = [],
        preferredJobDomains: [String] = [],
        roleFocus: RoleFocusPreference = .any,
        employmentType: EmploymentTypePreference = .any,
        sectorPreference: SectorPreference = .any,
        preferredStates: [String] = [],
        willingToRelocate: Bool = true,
        preferredMinQualification: QualificationLevel? = nil,
        expectedSalaryMinAnnual: Int? = nil,
        expectedSalaryMaxAnnual: Int? = nil,
        hasCompletedOnboarding: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.fullName = fullName
        self.dateOfBirth = dateOfBirth
        self.genderRaw = gender.rawValue
        self.state = state
        self.district = district
        self.domicileState = domicileState
        self.reservationCategory = reservationCategory
        self.highestQualificationRaw = highestQualification.rawValue
        self.primarySectorPreferences = primarySectorPreferences
        self.secondarySectorPreferences = secondarySectorPreferences
        self.preferredOrganisations = preferredOrganisations
        self.preferredJobDomains = preferredJobDomains
        self.roleFocusRaw = roleFocus.rawValue
        self.employmentTypeRaw = employmentType.rawValue
        self.sectorPreferenceRaw = sectorPreference.rawValue
        self.preferredStates = preferredStates
        self.willingToRelocate = willingToRelocate
        self.preferredMinQualificationRaw = preferredMinQualification?.rawValue
        self.expectedSalaryMinAnnual = expectedSalaryMinAnnual
        self.expectedSalaryMaxAnnual = expectedSalaryMaxAnnual
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.educationRecords = []
        self.skills = []
        self.interests = []
    }

    var gender: GenderOption {
        get { GenderOption(rawValue: genderRaw) ?? .preferNotToSay }
        set { genderRaw = newValue.rawValue }
    }

    var highestQualification: QualificationLevel {
        get { QualificationLevel(rawValue: highestQualificationRaw) ?? .other }
        set { highestQualificationRaw = newValue.rawValue }
    }

    var roleFocus: RoleFocusPreference {
        get { RoleFocusPreference(rawValue: roleFocusRaw) ?? .any }
        set { roleFocusRaw = newValue.rawValue }
    }

    var employmentType: EmploymentTypePreference {
        get { EmploymentTypePreference(rawValue: employmentTypeRaw) ?? .any }
        set { employmentTypeRaw = newValue.rawValue }
    }

    var sectorPreference: SectorPreference {
        get { SectorPreference(rawValue: sectorPreferenceRaw) ?? .any }
        set { sectorPreferenceRaw = newValue.rawValue }
    }

    var preferredMinQualification: QualificationLevel? {
        get { preferredMinQualificationRaw.flatMap(QualificationLevel.init(rawValue:)) }
        set { preferredMinQualificationRaw = newValue?.rawValue }
    }

    var primaryEducation: EducationRecord? {
        educationRecords.first(where: { $0.isPrimary }) ?? educationRecords.first
    }

    var displayName: String {
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "there" : trimmed
    }

    var firstName: String {
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "there" }
        return trimmed.split(separator: " ").first.map(String.init) ?? trimmed
    }

    var calculatedAge: Int? {
        guard let dob = dateOfBirth else { return nil }
        return AgeCalculator.age(from: dob, asOf: Date())
    }

    var completenessFraction: Double {
        let checks: [Bool] = [
            dateOfBirth != nil,
            !state.isEmpty,
            !educationRecords.isEmpty || !highestQualificationRaw.isEmpty,
            !skills.isEmpty,
            !interests.isEmpty,
            !primarySectorPreferences.isEmpty || !secondarySectorPreferences.isEmpty,
            !preferredOrganisations.isEmpty,
            !preferredJobDomains.isEmpty
        ]
        let completed = checks.filter { $0 }.count
        return Double(completed) / Double(checks.count)
    }

    func makeSnapshot() -> UserProfileSnapshot {
        UserProfileSnapshot(
            id: id,
            fullName: fullName,
            dateOfBirth: dateOfBirth,
            gender: gender,
            state: state,
            district: district,
            domicileState: domicileState,
            reservationCategory: reservationCategory,
            highestQualification: highestQualification,
            educationRecords: educationRecords.map { $0.makeSnapshot() },
            skills: skills.map(\.name),
            interests: interests.map(\.name),
            primarySectorPreferences: primarySectorPreferences,
            secondarySectorPreferences: secondarySectorPreferences,
            preferredOrganisations: preferredOrganisations,
            preferredJobDomains: preferredJobDomains,
            roleFocus: roleFocus,
            employmentType: employmentType,
            sectorPreference: sectorPreference,
            preferredStates: preferredStates,
            willingToRelocate: willingToRelocate,
            preferredMinQualification: preferredMinQualification
        )
    }
}

/// Thread-safe value snapshot passed to matching engine & background tasks (Swift 6 Sendable).
struct UserProfileSnapshot: Sendable, Equatable {
    var id: UUID
    var fullName: String
    var dateOfBirth: Date?
    var gender: GenderOption
    var state: String
    var district: String
    var domicileState: String
    var reservationCategory: String
    var highestQualification: QualificationLevel
    var educationRecords: [EducationSnapshot]
    var skills: [String]
    var interests: [String]
    var primarySectorPreferences: [String]
    var secondarySectorPreferences: [String]
    var preferredOrganisations: [String]
    var preferredJobDomains: [String]
    var roleFocus: RoleFocusPreference
    var employmentType: EmploymentTypePreference
    var sectorPreference: SectorPreference
    var preferredStates: [String]
    var willingToRelocate: Bool
    var preferredMinQualification: QualificationLevel?

    var primaryEducation: EducationSnapshot? {
        educationRecords.first(where: { $0.isPrimary }) ?? educationRecords.first
    }
}
