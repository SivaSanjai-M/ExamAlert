import Foundation
import SwiftUI

// MARK: - Opportunity Categories

enum OpportunityCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case governmentRecruitment = "government_recruitment"
    case competitiveExamination = "competitive_examination"
    case corporateRecruitment = "corporate_recruitment"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .governmentRecruitment: "Government Recruitment"
        case .competitiveExamination: "Competitive Examination"
        case .corporateRecruitment: "Corporate Recruitment"
        }
    }

    var shortName: String {
        switch self {
        case .governmentRecruitment: "Government"
        case .competitiveExamination: "Competitive Exam"
        case .corporateRecruitment: "Corporate"
        }
    }

    var subtitle: String {
        switch self {
        case .governmentRecruitment: "Central, state, UT & PSU vacancies"
        case .competitiveExamination: "Defence, civil & entrance examinations"
        case .corporateRecruitment: "Graduate drives & aptitude assessments"
        }
    }

    var systemImage: String {
        switch self {
        case .governmentRecruitment: "building.columns.fill"
        case .competitiveExamination: "doc.text.magnifyingglass"
        case .corporateRecruitment: "briefcase.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .governmentRecruitment: AppPalette.government
        case .competitiveExamination: AppPalette.exam
        case .corporateRecruitment: AppPalette.corporate
        }
    }
}

// MARK: - Opportunity Kind

enum OpportunityKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case directVacancy = "direct_vacancy"
    case examination = "examination"
    case graduateProgramme = "graduate_programme"
    case aptitudeAssessment = "aptitude_assessment"
    case fellowship = "fellowship"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .directVacancy: "Direct Vacancy"
        case .examination: "Examination"
        case .graduateProgramme: "Graduate Programme"
        case .aptitudeAssessment: "Aptitude Assessment"
        case .fellowship: "Fellowship / Trainee"
        }
    }
}

// MARK: - Sector / Employment Scope

enum OpportunitySector: String, CaseIterable, Identifiable, Codable, Sendable {
    case centralGovernment = "Central Government"
    case stateGovernment = "State Government"
    case unionTerritory = "Union Territory"
    case publicSector = "Public Sector (PSU)"
    case corporateExam = "Corporate Recruitment Exams"
    case campusOffCampus = "Campus & Off-Campus Hiring"
    case graduateTrainee = "Graduate Trainee Programmes"
    case privateAptitude = "Private Aptitude Tests"
    case defenceEntrance = "Defence Entrance Exams"
    case otherCompetitive = "Other Competitive Exams"

    var id: String { rawValue }

    var isPrimary: Bool {
        switch self {
        case .centralGovernment, .stateGovernment, .unionTerritory, .publicSector: true
        default: false
        }
    }

    var systemImage: String {
        switch self {
        case .centralGovernment: "building.columns.fill"
        case .stateGovernment: "map.fill"
        case .unionTerritory: "mappin.and.ellipse"
        case .publicSector: "building.2.fill"
        case .corporateExam: "laptopcomputer"
        case .campusOffCampus: "graduationcap.fill"
        case .graduateTrainee: "person.badge.plus"
        case .privateAptitude: "checklist.checked"
        case .defenceEntrance: "shield.fill"
        case .otherCompetitive: "star.circle.fill"
        }
    }
}

// MARK: - Education

enum QualificationLevel: String, CaseIterable, Identifiable, Codable, Comparable, Sendable {
    case tenthPass = "10th Pass"
    case twelfthPass = "12th Pass"
    case iti = "ITI"
    case diploma = "Diploma"
    case undergraduate = "Undergraduate Degree"
    case postgraduate = "Postgraduate Degree"
    case professional = "Professional Qualification"
    case other = "Other"

    var id: String { rawValue }

    var rank: Int {
        switch self {
        case .other: 0
        case .tenthPass: 1
        case .twelfthPass: 2
        case .iti: 3
        case .diploma: 4
        case .undergraduate: 5
        case .postgraduate: 6
        case .professional: 6
        }
    }

    var requiresDegreeDetails: Bool {
        switch self {
        case .diploma, .undergraduate, .postgraduate, .professional: true
        default: false
        }
    }

    var shortLabel: String {
        switch self {
        case .tenthPass: "10th"
        case .twelfthPass: "12th"
        case .iti: "ITI"
        case .diploma: "Diploma"
        case .undergraduate: "UG Degree"
        case .postgraduate: "PG Degree"
        case .professional: "Professional"
        case .other: "Other"
        }
    }

    static func < (lhs: QualificationLevel, rhs: QualificationLevel) -> Bool {
        lhs.rank < rhs.rank
    }
}

enum GraduationStatus: String, CaseIterable, Identifiable, Codable, Sendable {
    case currentlyStudying = "Currently Studying"
    case finalYear = "Final Year"
    case completed = "Completed Degree"
    case awaitingResults = "Awaiting Final Results"
    case discontinued = "Discontinued"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .currentlyStudying: "book.fill"
        case .finalYear: "hourglass"
        case .completed: "checkmark.seal.fill"
        case .awaitingResults: "clock.badge.questionmark"
        case .discontinued: "pause.circle.fill"
        }
    }

    var isOfficiallyCompleted: Bool {
        self == .completed
    }

    var summaryNote: String {
        switch self {
        case .currentlyStudying: "Some recruitments require completed degrees at the cut-off date."
        case .finalYear: "Eligible only where final-year candidates are explicitly allowed."
        case .completed: "Officially completed qualification."
        case .awaitingResults: "Verify the notification's result declaration cut-off date."
        case .discontinued: "Qualification is not completed."
        }
    }
}

// MARK: - Eligibility Match Status

enum EligibilityMatchStatus: String, CaseIterable, Identifiable, Codable, Sendable {
    case strongMatch = "strong_match"
    case potentialMatch = "potential_match"
    case matchWithConditions = "match_with_conditions"
    case insufficientInformation = "insufficient_information"
    case doesNotMeetCriteria = "does_not_meet_criteria"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .strongMatch: "Strong profile match"
        case .potentialMatch: "Potential match"
        case .matchWithConditions: "Match with conditions"
        case .insufficientInformation: "Insufficient information"
        case .doesNotMeetCriteria: "Does not meet specified criteria"
        }
    }

    var shortLabel: String {
        switch self {
        case .strongMatch: "Strong Match"
        case .potentialMatch: "Potential"
        case .matchWithConditions: "Conditional"
        case .insufficientInformation: "Verify Info"
        case .doesNotMeetCriteria: "Not Eligible"
        }
    }

    var systemImage: String {
        switch self {
        case .strongMatch: "checkmark.seal.fill"
        case .potentialMatch: "sparkles"
        case .matchWithConditions: "exclamationmark.triangle.fill"
        case .insufficientInformation: "questionmark.circle.fill"
        case .doesNotMeetCriteria: "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .strongMatch: AppPalette.matchStrong
        case .potentialMatch: AppPalette.matchPotential
        case .matchWithConditions: AppPalette.matchConditional
        case .insufficientInformation: AppPalette.matchUnknown
        case .doesNotMeetCriteria: AppPalette.matchIneligible
        }
    }

    var sortOrder: Int {
        switch self {
        case .strongMatch: 0
        case .potentialMatch: 1
        case .matchWithConditions: 2
        case .insufficientInformation: 3
        case .doesNotMeetCriteria: 4
        }
    }
}

// MARK: - Application Tracking Status

enum ApplicationStatus: String, CaseIterable, Identifiable, Codable, Sendable {
    case interested = "Interested"
    case notApplied = "Not Applied"
    case applicationInProgress = "Application in Progress"
    case applied = "Applied"
    case paymentCompleted = "Payment Completed"
    case admitCardAwaited = "Admit Card Awaited"
    case admitCardAvailable = "Admit Card Available"
    case examinationScheduled = "Examination Scheduled"
    case examinationCompleted = "Examination Completed"
    case resultAwaited = "Result Awaited"
    case qualified = "Qualified"
    case documentVerification = "Document Verification"
    case interview = "Interview"
    case finalSelection = "Final Selection"
    case notSelected = "Not Selected"

    var id: String { rawValue }

    var stageIndex: Int {
        switch self {
        case .interested: 0
        case .notApplied: 1
        case .applicationInProgress: 2
        case .applied: 3
        case .paymentCompleted: 4
        case .admitCardAwaited: 5
        case .admitCardAvailable: 6
        case .examinationScheduled: 7
        case .examinationCompleted: 8
        case .resultAwaited: 9
        case .qualified: 10
        case .documentVerification: 11
        case .interview: 12
        case .finalSelection: 13
        case .notSelected: 14
        }
    }

    var stageGroup: String {
        switch self {
        case .interested, .notApplied, .applicationInProgress: "Preparing"
        case .applied, .paymentCompleted: "Submitted"
        case .admitCardAwaited, .admitCardAvailable, .examinationScheduled: "Exam Ready"
        case .examinationCompleted, .resultAwaited: "Awaiting Result"
        case .qualified, .documentVerification, .interview: "Shortlisted"
        case .finalSelection: "Selected"
        case .notSelected: "Closed"
        }
    }

    var systemImage: String {
        switch self {
        case .interested: "heart.fill"
        case .notApplied: "circle.dashed"
        case .applicationInProgress: "pencil.line"
        case .applied: "paperplane.fill"
        case .paymentCompleted: "creditcard.fill"
        case .admitCardAwaited: "ticket"
        case .admitCardAvailable: "ticket.fill"
        case .examinationScheduled: "calendar.badge.clock"
        case .examinationCompleted: "checkmark.circle.fill"
        case .resultAwaited: "hourglass"
        case .qualified: "star.fill"
        case .documentVerification: "folder.badge.person.crop"
        case .interview: "person.2.fill"
        case .finalSelection: "trophy.fill"
        case .notSelected: "xmark.circle"
        }
    }

    var color: Color {
        switch self {
        case .interested, .notApplied: .secondary
        case .applicationInProgress: .orange
        case .applied, .paymentCompleted: AppPalette.primary
        case .admitCardAwaited, .admitCardAvailable, .examinationScheduled: AppPalette.exam
        case .examinationCompleted, .resultAwaited: .purple
        case .qualified, .documentVerification, .interview: .teal
        case .finalSelection: AppPalette.matchStrong
        case .notSelected: AppPalette.matchIneligible
        }
    }

    var requiresSubmissionConfirmation: Bool {
        switch self {
        case .applied, .paymentCompleted, .admitCardAwaited, .admitCardAvailable,
             .examinationScheduled, .examinationCompleted, .resultAwaited,
             .qualified, .documentVerification, .interview, .finalSelection:
            true
        default:
            false
        }
    }
}

// MARK: - Recruitment Event Type

enum RecruitmentEventType: String, CaseIterable, Identifiable, Codable, Sendable {
    case applicationOpening = "Application Opening"
    case applicationDeadline = "Application Deadline"
    case admitCardUpdate = "Admit Card Update"
    case examination = "Examination"
    case interview = "Interview"
    case documentVerification = "Document Verification"
    case result = "Result"
    case custom = "Custom Event"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .applicationOpening: "door.left.hand.open"
        case .applicationDeadline: "alarm.fill"
        case .admitCardUpdate: "ticket.fill"
        case .examination: "pencil.and.list.clipboard"
        case .interview: "person.2.fill"
        case .documentVerification: "doc.badge.gearshape.fill"
        case .result: "chart.bar.doc.horizontal.fill"
        case .custom: "calendar.badge.plus"
        }
    }

    var color: Color {
        switch self {
        case .applicationOpening: AppPalette.primary
        case .applicationDeadline: .red
        case .admitCardUpdate: .orange
        case .examination: AppPalette.exam
        case .interview: .teal
        case .documentVerification: .indigo
        case .result: AppPalette.matchStrong
        case .custom: .secondary
        }
    }
}

// MARK: - Reminder Types

enum ReminderType: String, CaseIterable, Identifiable, Codable, Sendable {
    case newMatchingOpportunity = "new_matching_opportunity"
    case applicationOpening = "application_opening"
    case sevenDaysBeforeDeadline = "seven_days_before_deadline"
    case threeDaysBeforeDeadline = "three_days_before_deadline"
    case oneDayBeforeDeadline = "one_day_before_deadline"
    case admitCardUpdate = "admit_card_update"
    case examinationApproaching = "examination_approaching"
    case interviewApproaching = "interview_approaching"
    case resultUpdate = "result_update"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .newMatchingOpportunity: "New matching opportunity"
        case .applicationOpening: "Application opening"
        case .sevenDaysBeforeDeadline: "7 days before deadline"
        case .threeDaysBeforeDeadline: "3 days before deadline"
        case .oneDayBeforeDeadline: "1 day before deadline"
        case .admitCardUpdate: "Admit card update"
        case .examinationApproaching: "Examination approaching"
        case .interviewApproaching: "Interview approaching"
        case .resultUpdate: "Result update"
        }
    }

    var descriptionText: String {
        switch self {
        case .newMatchingOpportunity: "Alerts when a newly synced opportunity matches your profile."
        case .applicationOpening: "Reminds you on the day applications open."
        case .sevenDaysBeforeDeadline: "Gives you a week to prepare documents and apply."
        case .threeDaysBeforeDeadline: "Mid-week nudge before closing."
        case .oneDayBeforeDeadline: "Final reminder 24 hours before closing."
        case .admitCardUpdate: "Notifies you of scheduled admit card checks."
        case .examinationApproaching: "Reminds you 3 days before your exam date."
        case .interviewApproaching: "Reminds you 2 days before an interview."
        case .resultUpdate: "Reminds you on expected result dates."
        }
    }

    var systemImage: String {
        switch self {
        case .newMatchingOpportunity: "sparkles"
        case .applicationOpening: "door.left.hand.open"
        case .sevenDaysBeforeDeadline: "7.circle.fill"
        case .threeDaysBeforeDeadline: "3.circle.fill"
        case .oneDayBeforeDeadline: "1.circle.fill"
        case .admitCardUpdate: "ticket.fill"
        case .examinationApproaching: "pencil.and.list.clipboard"
        case .interviewApproaching: "person.2.fill"
        case .resultUpdate: "checkmark.seal.fill"
        }
    }
}

// MARK: - Profile Preferences

enum RoleFocusPreference: String, CaseIterable, Identifiable, Codable, Sendable {
    case any = "Any"
    case technical = "Technical"
    case nonTechnical = "Non-Technical"
    case both = "Both Technical & Non-Technical"

    var id: String { rawValue }
}

enum EmploymentTypePreference: String, CaseIterable, Identifiable, Codable, Sendable {
    case any = "Any"
    case permanent = "Permanent"
    case contractual = "Contractual"
    case both = "Both Permanent & Contractual"

    var id: String { rawValue }
}

enum SectorPreference: String, CaseIterable, Identifiable, Codable, Sendable {
    case any = "Both Government & Private"
    case governmentOnly = "Government Focused"
    case privateOnly = "Private / Corporate Focused"

    var id: String { rawValue }
}

enum GenderOption: String, CaseIterable, Identifiable, Codable, Sendable {
    case preferNotToSay = "Prefer not to say"
    case female = "Female"
    case male = "Male"
    case nonBinary = "Non-binary / Other"

    var id: String { rawValue }
}

enum SourceFeedSupport: String, CaseIterable, Identifiable, Codable, Sendable {
    case rssFeed = "Official RSS Feed"
    case jsonEndpoint = "Structured JSON Feed"
    case publicWebPage = "Public Web Page (Best Effort)"
    case manualPortalOnly = "Official Portal (Manual Check)"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .rssFeed: "dot.radiowaves.left.and.right"
        case .jsonEndpoint: "curlybraces"
        case .publicWebPage: "doc.text.magnifyingglass"
        case .manualPortalOnly: "safari.fill"
        }
    }
}

enum VerificationStatus: String, CaseIterable, Identifiable, Codable, Sendable {
    case officialVerified = "Official Source"
    case feedImported = "Feed Imported (Verify PDF)"
    case userAdded = "Added Manually"
    case unverified = "Needs Verification"

    var id: String { rawValue }
}
