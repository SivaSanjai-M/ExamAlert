import XCTest
@testable import ExamAlert

final class EligibilityEngineTests: XCTestCase {
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func makeProfile(
        dob: Date? = nil,
        state: String = "Tamil Nadu",
        domicile: String = "Tamil Nadu",
        level: QualificationLevel = .undergraduate,
        status: GraduationStatus = .completed,
        branch: String = "Computer Science",
        skills: [String] = ["Analytical thinking", "Programming"],
        interests: [String] = ["Government administration", "Technology"],
        orgs: [String] = ["SSC"],
        category: String = ""
    ) -> UserProfileSnapshot {
        UserProfileSnapshot(
            id: UUID(),
            fullName: "Fixture User",
            dateOfBirth: dob ?? date(2002, 5, 1),
            gender: .preferNotToSay,
            state: state,
            district: "",
            domicileState: domicile,
            reservationCategory: category,
            highestQualification: level,
            educationRecords: [
                EducationSnapshot(
                    id: UUID(),
                    level: level,
                    degreeName: "B.E.",
                    branchOrSubject: branch,
                    institution: "",
                    graduationStatus: status,
                    currentYearOrSemester: "",
                    expectedGraduationMonth: nil,
                    expectedGraduationYear: nil,
                    completionMonth: 5,
                    completionYear: 2024,
                    percentageOrCGPA: "",
                    isPrimary: true
                )
            ],
            skills: skills,
            interests: interests,
            primarySectorPreferences: ["Central Government"],
            secondarySectorPreferences: [],
            preferredOrganisations: orgs,
            preferredJobDomains: [],
            roleFocus: .any,
            employmentType: .any,
            sectorPreference: .any,
            preferredStates: [],
            willingToRelocate: true,
            preferredMinQualification: nil
        )
    }

    private func makeOpportunity(
        org: String = "SSC",
        minQualification: QualificationLevel? = .undergraduate,
        allowsFinalYear: Bool? = nil,
        minAge: Int? = 18,
        maxAge: Int? = 30,
        cutOff: Date? = nil,
        relaxation: String? = nil,
        eligibleStates: [String] = [],
        domicileRequired: Bool? = nil,
        skills: [String] = ["Analytical thinking"]
    ) -> OpportunitySnapshot {
        OpportunitySnapshot(
            id: UUID(),
            externalKey: "test::fixture",
            title: "Test Fixture Opportunity",
            organisation: org,
            category: .governmentRecruitment,
            kind: .examination,
            sector: .centralGovernment,
            requiredMinQualification: minQualification,
            requiredSubjects: [],
            allowsFinalYear: allowsFinalYear,
            allowsAwaitingResults: nil,
            minAge: minAge,
            maxAge: maxAge,
            ageCutOffDate: cutOff ?? date(2026, 8, 1),
            ageRelaxationNote: relaxation,
            eligibleStates: eligibleStates,
            domicileRequired: domicileRequired,
            requiredSkills: skills,
            relatedInterests: [],
            roleType: nil,
            employmentType: nil,
            mandatoryConditionsNote: nil,
            applicationStartDate: nil,
            applicationEndDate: nil,
            examinationDate: nil,
            officialNotificationURL: nil,
            officialApplicationURL: nil,
            verificationStatus: .userAdded
        )
    }

    func testCompletedGraduateStrongMatch() {
        let result = EligibilityEngine.evaluate(
            profile: makeProfile(status: .completed),
            opportunity: makeOpportunity(),
            asOf: date(2026, 8, 1)
        )
        XCTAssertEqual(result.status, .strongMatch)
    }

    func testFinalYearStudentNotAssumedEligible() {
        let result = EligibilityEngine.evaluate(
            profile: makeProfile(status: .finalYear),
            opportunity: makeOpportunity(allowsFinalYear: nil),
            asOf: date(2026, 8, 1)
        )
        XCTAssertEqual(result.status, .matchWithConditions)
        XCTAssertFalse(result.manualVerificationItems.isEmpty)
    }

    func testFinalYearExplicitlyDisallowed() {
        let result = EligibilityEngine.evaluate(
            profile: makeProfile(status: .finalYear),
            opportunity: makeOpportunity(allowsFinalYear: false),
            asOf: date(2026, 8, 1)
        )
        XCTAssertEqual(result.status, .doesNotMeetCriteria)
    }

    func testMissingCriteriaReturnsInsufficientInformation() {
        let result = EligibilityEngine.evaluate(
            profile: makeProfile(),
            opportunity: makeOpportunity(minQualification: nil, minAge: nil, maxAge: nil),
            asOf: date(2026, 8, 1)
        )
        XCTAssertEqual(result.status, .insufficientInformation)
    }

    func testDomicileMismatchDisqualifiesWhenMandatory() {
        let result = EligibilityEngine.evaluate(
            profile: makeProfile(state: "Tamil Nadu", domicile: "Tamil Nadu"),
            opportunity: makeOpportunity(eligibleStates: ["Maharashtra"], domicileRequired: true),
            asOf: date(2026, 8, 1)
        )
        XCTAssertEqual(result.status, .doesNotMeetCriteria)
    }

    func testAgeAboveMaxWithRelaxationNoteIsConditional() {
        let result = EligibilityEngine.evaluate(
            profile: makeProfile(dob: date(1993, 1, 1)),
            opportunity: makeOpportunity(minAge: 18, maxAge: 30, cutOff: date(2026, 8, 1), relaxation: "3 years OBC / 5 years SC/ST"),
            asOf: date(2026, 8, 1)
        )
        XCTAssertEqual(result.status, .matchWithConditions)
    }
}
