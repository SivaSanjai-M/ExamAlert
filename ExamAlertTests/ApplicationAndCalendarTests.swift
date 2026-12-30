import XCTest
import SwiftData
@testable import ExamAlert

final class ApplicationAndCalendarTests: XCTestCase {
    @MainActor
    func testApplicationTrackingPersistence() throws {
        let container = PersistenceController.makeContainer(inMemory: true)
        let context = container.mainContext

        let opp = Opportunity(
            externalKey: "test::app-1",
            title: "Fixture Exam",
            organisation: "Fixture Authority",
            category: .competitiveExamination,
            kind: .examination,
            sector: .defenceEntrance
        )
        let app = ApplicationRecord(
            status: .applied,
            applicationNumber: "APP-2026-001",
            paymentConfirmed: true,
            examinationCentre: "Chennai",
            userConfirmedSubmission: true
        )
        app.opportunity = opp
        context.insert(opp)
        context.insert(app)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<ApplicationRecord>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.status, .applied)
        XCTAssertEqual(fetched.first?.applicationNumber, "APP-2026-001")
        XCTAssertTrue(fetched.first?.userConfirmedSubmission == true)
    }

    @MainActor
    func testCustomCalendarEventPersistence() throws {
        let container = PersistenceController.makeContainer(inMemory: true)
        let context = container.mainContext

        let event = RecruitmentEvent(
            title: "Document Verification Slot",
            eventType: .documentVerification,
            date: Date().addingTimeInterval(86400 * 10),
            location: "Regional Office"
        )
        context.insert(event)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<RecruitmentEvent>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.eventType, .documentVerification)
    }
}
