import Foundation
import SwiftData

@Model
final class OpportunitySource {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var providerKey: String
    var name: String
    var shortName: String
    var categoryRaw: String
    var sectorRaw: String
    var officialPortalURL: String
    var feedURL: String?
    var feedSupportRaw: String
    var sourceDescription: String
    var isOfficial: Bool
    var isEnabled: Bool
    var lastCheckedAt: Date?
    var lastSuccessfulSyncAt: Date?
    var lastErrorMessage: String?

    @Relationship(deleteRule: .nullify, inverse: \Opportunity.source)
    var opportunities: [Opportunity]

    init(
        id: UUID = UUID(),
        providerKey: String,
        name: String,
        shortName: String,
        category: OpportunityCategory,
        sector: OpportunitySector,
        officialPortalURL: String,
        feedURL: String? = nil,
        feedSupport: SourceFeedSupport = .manualPortalOnly,
        sourceDescription: String = "",
        isOfficial: Bool = true,
        isEnabled: Bool = true,
        lastCheckedAt: Date? = nil,
        lastSuccessfulSyncAt: Date? = nil,
        lastErrorMessage: String? = nil
    ) {
        self.id = id
        self.providerKey = providerKey
        self.name = name
        self.shortName = shortName
        self.categoryRaw = category.rawValue
        self.sectorRaw = sector.rawValue
        self.officialPortalURL = officialPortalURL
        self.feedURL = feedURL
        self.feedSupportRaw = feedSupport.rawValue
        self.sourceDescription = sourceDescription
        self.isOfficial = isOfficial
        self.isEnabled = isEnabled
        self.lastCheckedAt = lastCheckedAt
        self.lastSuccessfulSyncAt = lastSuccessfulSyncAt
        self.lastErrorMessage = lastErrorMessage
        self.opportunities = []
    }

    var category: OpportunityCategory {
        get { OpportunityCategory(rawValue: categoryRaw) ?? .governmentRecruitment }
        set { categoryRaw = newValue.rawValue }
    }

    var sector: OpportunitySector {
        get { OpportunitySector(rawValue: sectorRaw) ?? .centralGovernment }
        set { sectorRaw = newValue.rawValue }
    }

    var feedSupport: SourceFeedSupport {
        get { SourceFeedSupport(rawValue: feedSupportRaw) ?? .manualPortalOnly }
        set { feedSupportRaw = newValue.rawValue }
    }
}
