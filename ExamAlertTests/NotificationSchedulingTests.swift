import XCTest
@testable import ExamAlert

final class NotificationSchedulingTests: XCTestCase {
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 9))!
    }

    func testDeterministicIdentifiersPreventDuplicates() {
        let id = UUID()
        let first = NotificationPlanner.identifier(for: id, type: .threeDaysBeforeDeadline)
        let second = NotificationPlanner.identifier(for: id, type: .threeDaysBeforeDeadline)
        let different = NotificationPlanner.identifier(for: id, type: .oneDayBeforeDeadline)

        XCTAssertEqual(first, second)
        XCTAssertNotEqual(first, different)
    }

    func testPlansOnlyFutureEnabledReminders() {
        let now = date(2026, 12, 10)
        let start = date(2026, 12, 1)   // past -> skipped
        let end = date(2026, 12, 20)    // 10 days ahead -> 7d, 3d, 1d
        let exam = date(2027, 1, 15)    // future exam -> 3d before

        let specs = NotificationPlanner.planOpportunityReminders(
            opportunityID: UUID(),
            title: "Test Exam",
            organisation: "Test Org",
            applicationStartDate: start,
            applicationEndDate: end,
            examinationDate: exam,
            enabledTypes: Set(ReminderType.allCases),
            now: now,
            calendar: calendar
        )

        let types = Set(specs.map(\.reminderType))
        XCTAssertFalse(types.contains(.applicationOpening))
        XCTAssertTrue(types.contains(.sevenDaysBeforeDeadline))
        XCTAssertTrue(types.contains(.threeDaysBeforeDeadline))
        XCTAssertTrue(types.contains(.oneDayBeforeDeadline))
        XCTAssertTrue(types.contains(.examinationApproaching))
    }

    func testRespectsDisabledReminderTypes() {
        let now = date(2026, 12, 10)
        let end = date(2026, 12, 20)

        let specs = NotificationPlanner.planOpportunityReminders(
            opportunityID: UUID(),
            title: "Test Exam",
            organisation: "Test Org",
            applicationStartDate: nil,
            applicationEndDate: end,
            examinationDate: nil,
            enabledTypes: [.oneDayBeforeDeadline],
            now: now,
            calendar: calendar
        )

        XCTAssertEqual(specs.count, 1)
        XCTAssertEqual(specs.first?.reminderType, .oneDayBeforeDeadline)
    }
}
