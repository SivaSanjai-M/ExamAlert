import Foundation

/// Honest provider implementation for official corporate career portals
/// that do not expose a documented, permitted RSS or JSON feed.
struct CorporatePortalProvider: OpportunityDataProvider {
    let providerKey: String
    let displayName: String
    let category: OpportunityCategory = .corporateRecruitment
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
            .filter { $0.category == .corporateRecruitment }
            .map { desc in
                CorporatePortalProvider(
                    providerKey: desc.providerKey,
                    displayName: desc.name,
                    sector: desc.sector,
                    officialPortalURL: desc.officialPortalURL
                )
            }
    }
}
