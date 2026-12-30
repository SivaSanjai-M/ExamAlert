import Foundation

enum AgeCalculator {
    /// Calculates completed years of age from `dateOfBirth` as of `referenceDate`.
    static func age(from dateOfBirth: Date, asOf referenceDate: Date = Date(), calendar: Calendar = .current) -> Int? {
        guard dateOfBirth <= referenceDate else { return nil }
        let components = calendar.dateComponents([.year], from: dateOfBirth, to: referenceDate)
        return components.year
    }

    /// Returns detailed age breakdown (years, months, days) for helpful UI display.
    static func detailedAge(from dateOfBirth: Date, asOf referenceDate: Date = Date(), calendar: Calendar = .current) -> (years: Int, months: Int, days: Int)? {
        guard dateOfBirth <= referenceDate else { return nil }
        let components = calendar.dateComponents([.year, .month, .day], from: dateOfBirth, to: referenceDate)
        guard let years = components.year, let months = components.monthsOrZero, let days = components.daysOrZero else {
            return nil
        }
        return (years, months, days)
    }

    /// Evaluates whether an applicant's age falls inside `[minAge, maxAge]` as of `cutOffDate`.
    static func isWithinRange(
        dateOfBirth: Date,
        minAge: Int?,
        maxAge: Int?,
        asOf cutOffDate: Date = Date(),
        calendar: Calendar = .current
    ) -> AgeRangeCheck {
        guard let years = age(from: dateOfBirth, asOf: cutOffDate, calendar: calendar) else {
            return .invalidDOB
        }
        if let minAge, years < minAge {
            return .belowMinimum(actualAge: years, requiredMin: minAge)
        }
        if let maxAge, years > maxAge {
            return .aboveMaximum(actualAge: years, requiredMax: maxAge)
        }
        return .withinRange(actualAge: years)
    }

    enum AgeRangeCheck: Sendable, Equatable {
        case withinRange(actualAge: Int)
        case belowMinimum(actualAge: Int, requiredMin: Int)
        case aboveMaximum(actualAge: Int, requiredMax: Int)
        case invalidDOB
    }
}

private extension DateComponents {
    var monthsOrZero: Int? { month ?? 0 }
    var daysOrZero: Int? { day ?? 0 }
}
