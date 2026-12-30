import Foundation
import SwiftData

@Model
final class Opportunity {
    @Attribute(.unique) var id: UUID
    /// Stable deduplication key combining source identifier and external ID or URL.
    @Attribute(.unique) var externalKey: String

    var title: String
    var organisation: String
    var categoryRaw: String
    var kindRaw: String
    var sectorRaw: String
    var summary: String

    // Eligibility criteria (only populated when stated in official notification)
    var requiredMinQualificationRaw: String?
    var requiredSubjects: [String]
    var allowsFinalYear: Bool?
    var allowsAwaitingResults: Bool?
    var minAge: Int?
    var maxAge: Int?
    var ageCutOffDate: Date?
    var ageRelaxationNote: String?
    var eligibleStates: [String]
    var domicileRequired: Bool?
    var requiredSkills: [String]
    var relatedInterests: [String]
    var roleTypeRaw: String?
    var employmentTypeRaw: String?
    var mandatoryConditionsNote: String?

    // Recruitment details
    var vacancyDetails: String?
    var applicationStartDate: Date?
    var applicationEndDate: Date?
    var examinationDate: Date?
    var selectionStages: [String]
    var applicationFeeNote: String?
    var salaryNote: String?
    var importantConditions: [String]

    // Links & Verification
    var officialNotificationURL: String?
    var localPDFPath: String?
    var officialApplicationURL: String?
    var sourcePublicationDate: Date?
    var lastVerifiedDate: Date?
    var verificationStatusRaw: String
    var isOfficialGovernmentSource: Bool

    var createdAt: Date
    var updatedAt: Date

    var source: OpportunitySource?

    @Relationship(deleteRule: .cascade, inverse: \EligibilityAssessment.opportunity)
    var assessments: [EligibilityAssessment]

    @Relationship(deleteRule: .cascade, inverse: \ApplicationRecord.opportunity)
    var applicationRecords: [ApplicationRecord]

    @Relationship(deleteRule: .cascade, inverse: \SavedOpportunity.opportunity)
    var savedRecords: [SavedOpportunity]

    init(
        id: UUID = UUID(),
        externalKey: String,
        title: String,
        organisation: String,
        category: OpportunityCategory,
        kind: OpportunityKind = .examination,
        sector: OpportunitySector = .centralGovernment,
        summary: String = "",
        requiredMinQualification: QualificationLevel? = nil,
        requiredSubjects: [String] = [],
        allowsFinalYear: Bool? = nil,
        allowsAwaitingResults: Bool? = nil,
        minAge: Int? = nil,
        maxAge: Int? = nil,
        ageCutOffDate: Date? = nil,
        ageRelaxationNote: String? = nil,
        eligibleStates: [String] = [],
        domicileRequired: Bool? = nil,
        requiredSkills: [String] = [],
        relatedInterests: [String] = [],
        roleType: RoleFocusPreference? = nil,
        employmentType: EmploymentTypePreference? = nil,
        mandatoryConditionsNote: String? = nil,
        vacancyDetails: String? = nil,
        applicationStartDate: Date? = nil,
        applicationEndDate: Date? = nil,
        examinationDate: Date? = nil,
        selectionStages: [String] = [],
        applicationFeeNote: String? = nil,
        salaryNote: String? = nil,
        importantConditions: [String] = [],
        officialNotificationURL: String? = nil,
        localPDFPath: String? = nil,
        officialApplicationURL: String? = nil,
        sourcePublicationDate: Date? = nil,
        lastVerifiedDate: Date? = nil,
        verificationStatus: VerificationStatus = .userAdded,
        isOfficialGovernmentSource: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.externalKey = externalKey
        self.title = title
        self.organisation = organisation
        self.categoryRaw = category.rawValue
        self.kindRaw = kind.rawValue
        self.sectorRaw = sector.rawValue
        self.summary = summary
        self.requiredMinQualificationRaw = requiredMinQualification?.rawValue
        self.requiredSubjects = requiredSubjects
        self.allowsFinalYear = allowsFinalYear
        self.allowsAwaitingResults = allowsAwaitingResults
        self.minAge = minAge
        self.maxAge = maxAge
        self.ageCutOffDate = ageCutOffDate
        self.ageRelaxationNote = ageRelaxationNote
        self.eligibleStates = eligibleStates
        self.domicileRequired = domicileRequired
        self.requiredSkills = requiredSkills
        self.relatedInterests = relatedInterests
        self.roleTypeRaw = roleType?.rawValue
        self.employmentTypeRaw = employmentType?.rawValue
        self.mandatoryConditionsNote = mandatoryConditionsNote
        self.vacancyDetails = vacancyDetails
        self.applicationStartDate = applicationStartDate
        self.applicationEndDate = applicationEndDate
        self.examinationDate = examinationDate
        self.selectionStages = selectionStages
        self.applicationFeeNote = applicationFeeNote
        self.salaryNote = salaryNote
        self.importantConditions = importantConditions
        self.officialNotificationURL = officialNotificationURL
        self.localPDFPath = localPDFPath
        self.officialApplicationURL = officialApplicationURL
        self.sourcePublicationDate = sourcePublicationDate
        self.lastVerifiedDate = lastVerifiedDate
        self.verificationStatusRaw = verificationStatus.rawValue
        self.isOfficialGovernmentSource = isOfficialGovernmentSource
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.assessments = []
        self.applicationRecords = []
        self.savedRecords = []
    }

    var category: OpportunityCategory {
        get { OpportunityCategory(rawValue: categoryRaw) ?? .governmentRecruitment }
        set { categoryRaw = newValue.rawValue }
    }

    var kind: OpportunityKind {
        get { OpportunityKind(rawValue: kindRaw) ?? .examination }
        set { kindRaw = newValue.rawValue }
    }

    var sector: OpportunitySector {
        get { OpportunitySector(rawValue: sectorRaw) ?? .centralGovernment }
        set { sectorRaw = newValue.rawValue }
    }

    var requiredMinQualification: QualificationLevel? {
        get { requiredMinQualificationRaw.flatMap(QualificationLevel.init(rawValue:)) }
        set { requiredMinQualificationRaw = newValue?.rawValue }
    }

    var roleType: RoleFocusPreference? {
        get { roleTypeRaw.flatMap(RoleFocusPreference.init(rawValue:)) }
        set { roleTypeRaw = newValue?.rawValue }
    }

    var employmentType: EmploymentTypePreference? {
        get { employmentTypeRaw.flatMap(EmploymentTypePreference.init(rawValue:)) }
        set { employmentTypeRaw = newValue?.rawValue }
    }

    var verificationStatus: VerificationStatus {
        get { VerificationStatus(rawValue: verificationStatusRaw) ?? .unverified }
        set { verificationStatusRaw = newValue.rawValue }
    }

    var latestAssessment: EligibilityAssessment? {
        assessments.sorted(by: { $0.evaluatedAt > $1.evaluatedAt }).first
    }

    var activeApplication: ApplicationRecord? {
        applicationRecords.first
    }

    var isSaved: Bool {
        !savedRecords.isEmpty
    }

    var daysUntilDeadline: Int? {
        guard let endDate = applicationEndDate else { return nil }
        return Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: endDate)
        ).day
    }

    var isDeadlinePassed: Bool {
        guard let days = daysUntilDeadline else { return false }
        return days < 0
    }

    var hasIncompleteInformation: Bool {
        requiredMinQualification == nil || (minAge == nil && maxAge == nil) || applicationEndDate == nil
    }

    func makeSnapshot() -> OpportunitySnapshot {
        OpportunitySnapshot(
            id: id,
            externalKey: externalKey,
            title: title,
            organisation: organisation,
            category: category,
            kind: kind,
            sector: sector,
            requiredMinQualification: requiredMinQualification,
            requiredSubjects: requiredSubjects,
            allowsFinalYear: allowsFinalYear,
            allowsAwaitingResults: allowsAwaitingResults,
            minAge: minAge,
            maxAge: maxAge,
            ageCutOffDate: ageCutOffDate,
            ageRelaxationNote: ageRelaxationNote,
            eligibleStates: eligibleStates,
            domicileRequired: domicileRequired,
            requiredSkills: requiredSkills,
            relatedInterests: relatedInterests,
            roleType: roleType,
            employmentType: employmentType,
            mandatoryConditionsNote: mandatoryConditionsNote,
            applicationStartDate: applicationStartDate,
            applicationEndDate: applicationEndDate,
            examinationDate: examinationDate,
            officialNotificationURL: officialNotificationURL,
            officialApplicationURL: officialApplicationURL,
            verificationStatus: verificationStatus
        )
    }
}

struct OpportunitySnapshot: Sendable, Equatable, Identifiable {
    var id: UUID
    var externalKey: String
    var title: String
    var organisation: String
    var category: OpportunityCategory
    var kind: OpportunityKind
    var sector: OpportunitySector
    var requiredMinQualification: QualificationLevel?
    var requiredSubjects: [String]
    var allowsFinalYear: Bool?
    var allowsAwaitingResults: Bool?
    var minAge: Int?
    var maxAge: Int?
    var ageCutOffDate: Date?
    var ageRelaxationNote: String?
    var eligibleStates: [String]
    var domicileRequired: Bool?
    var requiredSkills: [String]
    var relatedInterests: [String]
    var roleType: RoleFocusPreference?
    var employmentType: EmploymentTypePreference?
    var mandatoryConditionsNote: String?
    var applicationStartDate: Date?
    var applicationEndDate: Date?
    var examinationDate: Date?
    var officialNotificationURL: String?
    var officialApplicationURL: String?
    var verificationStatus: VerificationStatus
}
