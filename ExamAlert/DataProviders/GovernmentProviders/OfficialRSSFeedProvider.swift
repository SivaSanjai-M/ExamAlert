import Foundation

struct OfficialRSSFeedProvider: OpportunityDataProvider {
    let providerKey: String
    let displayName: String
    let category: OpportunityCategory
    let sector: OpportunitySector
    let officialPortalURL: String
    let feedURL: String
    let feedSupport: SourceFeedSupport = .rssFeed
    let isGovernment: Bool

    func fetchOpportunities(using client: any HTTPFetching) async -> ProviderFetchResult {
        let now = Date()
        do {
            let data = try await NetworkClient.fetchData(from: feedURL, using: client)
            let items = try RSSFeedParser.parse(data: data)
            let dtos = items.map { item in
                DiscoveredOpportunityDTO(
                    externalID: item.id,
                    title: item.title,
                    organisation: displayName,
                    category: category,
                    kind: category == .competitiveExamination ? .examination : .directVacancy,
                    sector: sector,
                    summary: item.summary,
                    requiredMinQualification: nil,
                    requiredSubjects: [],
                    allowsFinalYear: nil,
                    allowsAwaitingResults: nil,
                    minAge: nil,
                    maxAge: nil,
                    ageCutOffDate: nil,
                    ageRelaxationNote: nil,
                    eligibleStates: [],
                    domicileRequired: nil,
                    requiredSkills: [],
                    relatedInterests: [],
                    vacancyDetails: nil,
                    applicationStartDate: nil,
                    applicationEndDate: nil,
                    examinationDate: nil,
                    selectionStages: [],
                    applicationFeeNote: nil,
                    salaryNote: nil,
                    importantConditions: [],
                    officialNotificationURL: item.link ?? officialPortalURL,
                    officialApplicationURL: officialPortalURL,
                    sourcePublicationDate: item.publishedDate,
                    verificationStatus: .feedImported,
                    isOfficialGovernmentSource: isGovernment
                )
            }
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: dtos,
                outcome: .fetched(count: dtos.count)
            )
        } catch {
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: [],
                outcome: .failed(message: error.localizedDescription)
            )
        }
    }
}

struct OfficialJSONFeedProvider: OpportunityDataProvider {
    let providerKey: String
    let displayName: String
    let category: OpportunityCategory
    let sector: OpportunitySector
    let officialPortalURL: String
    let feedURL: String
    let feedSupport: SourceFeedSupport = .jsonEndpoint

    func fetchOpportunities(using client: any HTTPFetching) async -> ProviderFetchResult {
        let now = Date()
        do {
            let data = try await NetworkClient.fetchData(from: feedURL, using: client)
            let dtos = try DiscoveredOpportunityDTO.decodeFeed(from: data)
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: dtos,
                outcome: .fetched(count: dtos.count)
            )
        } catch {
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: [],
                outcome: .failed(message: error.localizedDescription)
            )
        }
    }
}
