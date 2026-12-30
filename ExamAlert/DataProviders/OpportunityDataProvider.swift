import Foundation

enum ProviderSyncOutcome: Sendable, Equatable {
    case fetched(count: Int)
    case manualPortalRequired(portalURL: String)
    case failed(message: String)
}

struct ProviderFetchResult: Sendable {
    let providerKey: String
    let providerName: String
    let officialPortalURL: String
    let checkedAt: Date
    let opportunities: [DiscoveredOpportunityDTO]
    let outcome: ProviderSyncOutcome
}

/// Modular provider contract for official RSS feeds, documented JSON endpoints,
/// and official portals that require manual checking.
protocol OpportunityDataProvider: Sendable {
    var providerKey: String { get }
    var displayName: String { get }
    var category: OpportunityCategory { get }
    var sector: OpportunitySector { get }
    var officialPortalURL: String { get }
    var feedSupport: SourceFeedSupport { get }

    func fetchOpportunities(using client: any HTTPFetching) async -> ProviderFetchResult
}

struct SyncSummary: Sendable {
    var checkedAt: Date
    var totalProvidersChecked: Int
    var newlyAddedCount: Int
    var updatedCount: Int
    var manualOnlyCount: Int
    var failedCount: Int
    var lastError: String?
    var isLikelyOffline: Bool
}
