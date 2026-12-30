import Foundation

/// Swift 6 Sendable wrapper around Foundation's modern `Date.FormatStyle` API.
struct SafeDateFormat: Sendable {
    private let formatter: @Sendable (Date) -> String

    init(_ formatter: @escaping @Sendable (Date) -> String) {
        self.formatter = formatter
    }

    func string(from date: Date) -> String {
        formatter(date)
    }
}

enum DateFormatting {
    static let mediumDate = SafeDateFormat { date in
        date.formatted(date: .abbreviated, time: .omitted)
    }

    static let fullDayHeader = SafeDateFormat { date in
        date.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    static let monthYearHeader = SafeDateFormat { date in
        date.formatted(.dateTime.month(.wide).year())
    }

    static let shortDate = SafeDateFormat { date in
        date.formatted(.dateTime.day().month(.abbreviated).year())
    }

    static let compactDayMonth = SafeDateFormat { date in
        date.formatted(.dateTime.day().month(.abbreviated))
    }

    static func monthName(_ month: Int) -> String {
        guard (1...12).contains(month) else { return "" }
        return Calendar.current.monthSymbols[month - 1]
    }

    static func relativeDeadlineLabel(for date: Date?, now: Date = Date()) -> String {
        guard let date else { return "Deadline not announced" }
        let cal = Calendar.current
        let startNow = cal.startOfDay(for: now)
        let startTarget = cal.startOfDay(for: date)
        let days = cal.dateComponents([.day], from: startNow, to: startTarget).day ?? 0

        if days < 0 {
            return "Closed \(abs(days))d ago"
        } else if days == 0 {
            return "Closes today"
        } else if days == 1 {
            return "Closes tomorrow"
        } else if days <= 30 {
            return "\(days) days left"
        } else {
            return shortDate.string(from: date)
        }
    }

    static func greeting(for date: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Hello"
        }
    }
}
