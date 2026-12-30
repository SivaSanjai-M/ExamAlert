import Foundation

/// Honest provider implementation for official government recruitment portals
/// that do not expose a documented, permitted RSS or JSON feed.
/// Does NOT scrape, bypass CAPTCHAs, or invent vacancies.
struct GovernmentPortalProvider: OpportunityDataProvider {
    let providerKey: String
    let displayName: String
    let category: OpportunityCategory
    let sector: OpportunitySector
    let officialPortalURL: String
    let feedSupport: SourceFeedSupport = .manualPortalOnly

    func fetchOpportunities(using client: any HTTPFetching) async -> ProviderFetchResult {
        ProviderFetchResult(
            providerKey: providerKey,
            providerName: displayName,
            officialPortalURL: officialPortalURL,
            checkedAt: Date(),
            opportunities: [],
            outcome: .manualPortalRequired(portalURL: officialPortalURL)
        )
    }

    static func defaultProviders() -> [any OpportunityDataProvider] {
        OfficialSourceRegistry.verifiedAuthorities
            .filter { $0.category != .corporateRecruitment }
            .map { desc in
                GovernmentPortalProvider(
                    providerKey: desc.providerKey,
                    displayName: desc.name,
                    category: desc.category,
                    sector: desc.sector,
                    officialPortalURL: desc.officialPortalURL
                )
            }
    }
}
