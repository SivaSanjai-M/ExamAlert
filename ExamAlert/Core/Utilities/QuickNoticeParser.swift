import Foundation

struct ExtractedNoticeDraft: Sendable, Equatable {
    var title: String?
    var organisation: String?
    var minQualification: QualificationLevel?
    var allowsFinalYear: Bool?
    var minAge: Int?
    var maxAge: Int?
    var closingDate: Date?
    var url: String?
}

/// Offline text helper that extracts obvious fields from a copy-pasted recruitment notice
/// so users do not have to retype every field manually.
enum QuickNoticeParser {
    static func extract(from rawText: String) -> ExtractedNoticeDraft {
        let text = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return ExtractedNoticeDraft() }

        var draft = ExtractedNoticeDraft()

        // 1. First meaningful line as title
        let lines = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if let firstLine = lines.first {
            draft.title = String(firstLine.prefix(120))
        }

        // 2. Match known organisations using word boundaries to prevent false substring hits
        let knownOrgs = [
            "UPSC", "SSC", "TNPSC", "Puducherry", "RRB", "IBPS", "AFCAT",
            "TCS NQT", "TCS", "Infosys", "Wipro", "Cognizant", "Accenture",
            "Employment News", "NCS"
        ]
        for org in knownOrgs {
            if matchesWholeWord(org, in: text) {
                draft.organisation = org
                break
            }
        }

        // 3. Qualification keywords using word boundaries (prevents "iti" matching "conditions"/"positions")
        let lower = text.lowercased()
        if containsAnyWord(["postgraduate", "post graduate", "master's", "m\\.sc", "m\\.tech"], in: lower) {
            draft.minQualification = .postgraduate
        } else if containsAnyWord(["bachelor", "bachelor's", "graduate", "degree", "b\\.e\\.", "b\\.tech", "b\\.sc"], in: lower) {
            draft.minQualification = .undergraduate
        } else if containsAnyWord(["diploma"], in: lower) {
            draft.minQualification = .diploma
        } else if containsAnyWord(["iti"], in: lower) {
            draft.minQualification = .iti
        } else if containsAnyWord(["12th", "hsc", "higher secondary"], in: lower) {
            draft.minQualification = .twelfthPass
        } else if containsAnyWord(["10th", "sslc", "matric", "matriculation"], in: lower) {
            draft.minQualification = .tenthPass
        }

        // 4. Final-year indicator
        if lower.contains("final year") {
            if lower.contains("not eligible") || lower.contains("must have passed") {
                draft.allowsFinalYear = false
            } else if lower.contains("can apply") || lower.contains("may apply") || lower.contains("eligible") {
                draft.allowsFinalYear = true
            }
        }

        // 5. Age range (e.g. "18-30 years", "18 to 32 years", "age 21 – 30")
        if let range = firstMatch(in: text, pattern: #"\b([1-6][0-9])\s*(?:-|–|to)\s*([1-6][0-9])\s*(?:years|yrs)?\b"#),
           range.count == 3,
           let low = Int(range[1]),
           let high = Int(range[2]),
           low >= 16, high >= low, high <= 65 {
            draft.minAge = low
            draft.maxAge = high
        } else if let maxMatch = firstMatch(in: text, pattern: #"(?:maximum|upper|max)\s+age[^0-9]{0,12}([1-6][0-9])"#),
                  maxMatch.count == 2,
                  let high = Int(maxMatch[1]) {
            draft.maxAge = high
        }

        // 6. First date found (dd/MM/yyyy, dd-MM-yyyy, dd MMM yyyy)
        draft.closingDate = extractDate(from: text)

        // 7. First HTTPS/HTTP URL
        if let urlMatch = firstMatch(in: text, pattern: #"(https?://[^\s<>"]+)"#), urlMatch.count >= 2 {
            draft.url = urlMatch[1].trimmingCharacters(in: CharacterSet(charactersIn: ".,);]"))
        }

        return draft
    }

    private static func matchesWholeWord(_ phrase: String, in text: String) -> Bool {
        let escaped = NSRegularExpression.escapedPattern(for: phrase)
        return firstMatch(in: text, pattern: "\\b\(escaped)\\b") != nil
    }

    private static func containsAnyWord(_ patterns: [String], in lowerText: String) -> Bool {
        patterns.contains { pat in
            firstMatch(in: lowerText, pattern: "\\b\(pat)(?!\\w)") != nil
        }
    }

    private static func firstMatch(in text: String, pattern: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        let ns = text as NSString
        guard let match = regex.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else {
            return nil
        }
        return (0..<match.numberOfRanges).map { idx in
            let r = match.range(at: idx)
            return r.location == NSNotFound ? "" : ns.substring(with: r)
        }
    }

    private static func extractDate(from text: String) -> Date? {
        let candidates: [(pattern: String, formats: [String])] = [
            (#"\b(\d{1,2}[/-]\d{1,2}[/-]\d{4})\b"#, ["dd/MM/yyyy", "dd-MM-yyyy", "d/M/yyyy", "d-M-yyyy"]),
            (#"\b(\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})\b"#, ["dd MMM yyyy", "dd MMMM yyyy", "d MMM yyyy", "d MMMM yyyy"])
        ]
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current

        for candidate in candidates {
            if let match = firstMatch(in: text, pattern: candidate.pattern), match.count >= 2 {
                let raw = match[1]
                for format in candidate.formats {
                    formatter.dateFormat = format
                    if let parsed = formatter.date(from: raw) {
                        return parsed
                    }
                }
            }
        }
        return nil
    }
}
