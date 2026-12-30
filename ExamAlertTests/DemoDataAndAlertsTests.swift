import XCTest
import SwiftData
@testable import ExamAlert

final class DemoDataAndAlertsTests: XCTestCase {
    @MainActor
    func testLoadAndClearDemoDataLeavesNoOrphans() throws {
        let container = PersistenceController.makeContainer(inMemory: true)
        let context = container.mainContext

        let profile = UserProfile(
            fullName: "Test Candidate",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -22, to: Date()),
            state: "Tamil Nadu",
            domicileState: "Tamil Nadu",
            highestQualification: .undergraduate,
            hasCompletedOnboarding: true
        )
        let edu = EducationRecord(
            level: .undergraduate,
            degreeName: "B.E.",
            branchOrSubject: "Computer Science",
            graduationStatus: .completed,
            isPrimary: true
        )
        edu.profile = profile
        context.insert(profile)
        context.insert(edu)
        try context.save()

        let loaded = SampleDataSeeder.loadDemoData(context: context, profile: profile)
        XCTAssertEqual(loaded.opportunities, 5)
        XCTAssertEqual(loaded.applications, 3)
        XCTAssertEqual(loaded.events, 2)
        XCTAssertTrue(SampleDataSeeder.hasDemoData(context: context))

        // Loading twice must NOT duplicate demo records
        let secondLoad = SampleDataSeeder.loadDemoData(context: context, profile: profile)
        XCTAssertEqual(secondLoad.opportunities, 0)

        // All 5 demo opportunities should have eligibility assessments calculated
        let opps = try context.fetch(FetchDescriptor<Opportunity>())
        XCTAssertEqual(opps.count, 5)
        for opp in opps {
            XCTAssertNotNil(opp.latestAssessment, "Expected eligibility assessment for \(opp.title)")
            XCTAssertTrue(opp.title.hasPrefix("[DEMO]"))
        }

        // Clearing demo data removes opportunities, cascaded applications, and demo events
        SampleDataSeeder.clearDemoData(context: context)
        XCTAssertFalse(SampleDataSeeder.hasDemoData(context: context))
        XCTAssertEqual(try context.fetch(FetchDescriptor<Opportunity>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<ApplicationRecord>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<RecruitmentEvent>()).count, 0)
        // Profile itself must remain untouched
        XCTAssertEqual(try context.fetch(FetchDescriptor<UserProfile>()).count, 1)
    }

    func testSampleDemoOpportunitiesPlanFutureReminders() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let end = cal.date(byAdding: .day, value: 3, to: today)!
        let exam = cal.date(byAdding: .day, value: 28, to: today)!

        let specs = NotificationPlanner.planOpportunityReminders(
            opportunityID: UUID(),
            title: "[DEMO] Graduate Combined Administrative Exam",
            organisation: "Sample Central Commission",
            applicationStartDate: cal.date(byAdding: .day, value: -5, to: today),
            applicationEndDate: end,
            examinationDate: exam,
            enabledTypes: Set(ReminderType.allCases),
            now: today,
            calendar: cal
        )

        let types = Set(specs.map(\.reminderType))
        XCTAssertTrue(types.contains(.oneDayBeforeDeadline))
        XCTAssertTrue(types.contains(.threeDaysBeforeDeadline))
        XCTAssertTrue(types.contains(.examinationApproaching))
    }
}
