import Foundation

enum OpportunityImporter {
    /// Generates a deterministic deduplication key for any opportunity.
    static func externalKey(sourceKey: String, identifierOrURL: String) -> String {
        let normalizedSource = sourceKey.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedID = identifierOrURL
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "\\s+", with: "-", options: .regularExpression)
        return "\(normalizedSource)::\(normalizedID)"
    }
}
