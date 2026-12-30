import Foundation

/// Documented JSON contract for optional future server-backed or permitted public JSON feeds.
struct OpportunityFeedEnvelopeDTO: Codable, Sendable {
    var sourceName: String?
    var updatedAt: Date?
    var items: [DiscoveredOpportunityDTO]
}

struct DiscoveredOpportunityDTO: Codable, Sendable, Equatable {
    var externalID: String
    var title: String
    var organisation: String
    var category: OpportunityCategory
    var kind: OpportunityKind
    var sector: OpportunitySector
    var summary: String
    var requiredMinQualification: QualificationLevel?
    var requiredSubjects: [String]
    var allowsFinalYear: Bool?
    var allowsAwaitingResults: Bool?
    var minAge: Int?
    var maxAge: Int?
    var ageCutOffDate: Date?
    var ageRelaxationNote: String?
    var eligibleStates: [String]
    var domicileRequired: Bool?
    var requiredSkills: [String]
    var relatedInterests: [String]
    var vacancyDetails: String?
    var applicationStartDate: Date?
    var applicationEndDate: Date?
    var examinationDate: Date?
    var selectionStages: [String]
    var applicationFeeNote: String?
    var salaryNote: String?
    var importantConditions: [String]
    var officialNotificationURL: String?
    var officialApplicationURL: String?
    var sourcePublicationDate: Date?
    var verificationStatus: VerificationStatus
    var isOfficialGovernmentSource: Bool

    static func decodeFeed(from data: Data) throws -> [DiscoveredOpportunityDTO] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let envelope = try? decoder.decode(OpportunityFeedEnvelopeDTO.self, from: data) {
            return envelope.items
        }
        do {
            return try decoder.decode([DiscoveredOpportunityDTO].self, from: data)
        } catch {
            throw NetworkError.parsingFailed(error.localizedDescription)
        }
    }
}
