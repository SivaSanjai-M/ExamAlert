import XCTest
import SwiftData
@testable import ExamAlert

final class ProfileAndAgeTests: XCTestCase {
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    private func makeDate(year: Int, month: Int, day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    func testAgeCalculationExactBirthday() {
        let dob = makeDate(year: 2002, month: 6, day: 15)
        let beforeBirthday = makeDate(year: 2026, month: 6, day: 14)
        let onBirthday = makeDate(year: 2026, month: 6, day: 15)

        XCTAssertEqual(AgeCalculator.age(from: dob, asOf: beforeBirthday, calendar: calendar), 23)
        XCTAssertEqual(AgeCalculator.age(from: dob, asOf: onBirthday, calendar: calendar), 24)
    }

    func testFutureDOIReturnsNil() {
        let futureDOB = makeDate(year: 2030, month: 1, day: 1)
        let now = makeDate(year: 2026, month: 12, day: 30)
        XCTAssertNil(AgeCalculator.age(from: futureDOB, asOf: now, calendar: calendar))
    }

    func testAgeRangeBoundaries() {
        let dob = makeDate(year: 2005, month: 1, day: 1)
        let cutOff = makeDate(year: 2026, month: 1, day: 1) // 21 years old

        XCTAssertEqual(
            AgeCalculator.isWithinRange(dateOfBirth: dob, minAge: 21, maxAge: 30, asOf: cutOff, calendar: calendar),
            .withinRange(actualAge: 21)
        )
        XCTAssertEqual(
            AgeCalculator.isWithinRange(dateOfBirth: dob, minAge: 22, maxAge: 30, asOf: cutOff, calendar: calendar),
            .belowMinimum(actualAge: 21, requiredMin: 22)
        )
        XCTAssertEqual(
            AgeCalculator.isWithinRange(dateOfBirth: dob, minAge: 18, maxAge: 20, asOf: cutOff, calendar: calendar),
            .aboveMaximum(actualAge: 21, requiredMax: 20)
        )
    }

    @MainActor
    func testProfilePersistenceAndUpdate() throws {
        let container = PersistenceController.makeContainer(inMemory: true)
        let context = container.mainContext

        let profile = UserProfile(
            fullName: "Test Candidate",
            dateOfBirth: makeDate(year: 2003, month: 4, day: 10),
            state: "Tamil Nadu",
            domicileState: "Tamil Nadu",
            highestQualification: .undergraduate,
            hasCompletedOnboarding: true
        )
        let edu = EducationRecord(
            level: .undergraduate,
            degreeName: "B.E.",
            branchOrSubject: "Computer Science",
            graduationStatus: .finalYear,
            isPrimary: true
        )
        edu.profile = profile
        context.insert(profile)
        context.insert(edu)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<UserProfile>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.primaryEducation?.graduationStatus, .finalYear)

        // Simulate graduation status change
        fetched.first?.primaryEducation?.graduationStatus = .completed
        try context.save()

        let refetched = try context.fetch(FetchDescriptor<UserProfile>())
        XCTAssertEqual(refetched.first?.primaryEducation?.graduationStatus, .completed)
    }
}
