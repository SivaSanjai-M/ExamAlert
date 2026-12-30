import Foundation
import SwiftData

@MainActor
final class OpportunityDiscoveryService {
    private let client: any HTTPFetching

    init(client: any HTTPFetching = URLSessionHTTPClient()) {
        self.client = client
    }

    /// Builds active providers from stored OpportunitySource rows (including user-added RSS/JSON feeds).
    func buildProviders(from sources: [OpportunitySource]) -> [any OpportunityDataProvider] {
        sources.filter(\.isEnabled).map { source in
            if let feedURL = source.feedURL?.trimmingCharacters(in: .whitespacesAndNewlines), !feedURL.isEmpty {
                switch source.feedSupport {
                case .rssFeed:
                    return OfficialRSSFeedProvider(
                        providerKey: source.providerKey,
                        displayName: source.shortName,
                        category: source.category,
                        sector: source.sector,
                        officialPortalURL: source.officialPortalURL,
                        feedURL: feedURL,
                        isGovernment: source.category != .corporateRecruitment
                    )
                case .jsonEndpoint:
                    return OfficialJSONFeedProvider(
                        providerKey: source.providerKey,
                        displayName: source.shortName,
                        category: source.category,
                        sector: source.sector,
                        officialPortalURL: source.officialPortalURL,
                        feedURL: feedURL
                    )
                case .publicWebPage:
                    return PublicWebPageProvider(
                        providerKey: source.providerKey,
                        displayName: source.shortName,
                        category: source.category,
                        sector: source.sector,
                        officialPortalURL: feedURL,
                        isGovernment: source.category != .corporateRecruitment
                    )
                case .manualPortalOnly:
                    break
                }
            }
            if source.feedSupport == .publicWebPage {
                return PublicWebPageProvider(
                    providerKey: source.providerKey,
                    displayName: source.shortName,
                    category: source.category,
                    sector: source.sector,
                    officialPortalURL: source.officialPortalURL,
                    isGovernment: source.category != .corporateRecruitment
                )
            }
            if source.category == .corporateRecruitment {
                return CorporatePortalProvider(
                    providerKey: source.providerKey,
                    displayName: source.shortName,
                    sector: source.sector,
                    officialPortalURL: source.officialPortalURL
                )
            } else {
                return GovernmentPortalProvider(
                    providerKey: source.providerKey,
                    displayName: source.shortName,
                    category: source.category,
                    sector: source.sector,
                    officialPortalURL: source.officialPortalURL
                )
            }
        }
    }

    /// Runs a polite, non-aggressive refresh across enabled providers and merges deduplicated results into SwiftData.
    func syncAll(context: ModelContext, profile: UserProfile?) async -> SyncSummary {
        let sources = (try? context.fetch(FetchDescriptor<OpportunitySource>())) ?? []
        let providers = buildProviders(from: sources)
        let sourcesByKey = Dictionary(uniqueKeysWithValues: sources.map { ($0.providerKey, $0) })

        var newlyAdded = 0
        var updated = 0
        var manualOnly = 0
        var failed = 0
        var lastError: String?
        var isLikelyOffline = false

        for provider in providers {
            let result = await provider.fetchOpportunities(using: client)
            if let source = sourcesByKey[result.providerKey] {
                source.lastCheckedAt = result.checkedAt
                switch result.outcome {
                case .fetched:
                    source.lastSuccessfulSyncAt = result.checkedAt
                    source.lastErrorMessage = nil
                    let merge = mergeOpportunities(
                        result.opportunities,
                        source: source,
                        context: context,
                        profile: profile
                    )
                    newlyAdded += merge.added
                    updated += merge.updated
                case .manualPortalRequired:
                    manualOnly += 1
                    source.lastErrorMessage = nil
                case .failed(let message):
                    failed += 1
                    lastError = message
                    source.lastErrorMessage = message
                    if message.localizedCaseInsensitiveContains("No internet") {
                        isLikelyOffline = true
                    }
                }
            }
        }

        try? context.save()
        return SyncSummary(
            checkedAt: Date(),
            totalProvidersChecked: providers.count,
            newlyAddedCount: newlyAdded,
            updatedCount: updated,
            manualOnlyCount: manualOnly,
            failedCount: failed,
            lastError: lastError,
            isLikelyOffline: isLikelyOffline
        )
    }

    @discardableResult
    func mergeOpportunities(
        _ dtos: [DiscoveredOpportunityDTO],
        source: OpportunitySource?,
        context: ModelContext,
        profile: UserProfile?
    ) -> (added: Int, updated: Int) {
        let existing = (try? context.fetch(FetchDescriptor<Opportunity>())) ?? []
        var byKey = Dictionary(uniqueKeysWithValues: existing.map { ($0.externalKey, $0) })
        let sourceKey = source?.providerKey ?? "imported"
        let profileSnapshot = profile?.makeSnapshot()

        var added = 0
        var updated = 0

        for dto in dtos {
            let key = OpportunityImporter.externalKey(sourceKey: sourceKey, identifierOrURL: dto.externalID)
            if let current = byKey[key] {
                let changed = current.title != dto.title
                    || current.applicationEndDate != dto.applicationEndDate
                    || current.examinationDate != dto.examinationDate
                    || current.officialNotificationURL != dto.officialNotificationURL
                    || current.summary != dto.summary
                if changed {
                    current.title = dto.title
                    current.summary = dto.summary
                    current.applicationStartDate = dto.applicationStartDate ?? current.applicationStartDate
                    current.applicationEndDate = dto.applicationEndDate ?? current.applicationEndDate
                    current.examinationDate = dto.examinationDate ?? current.examinationDate
                    current.officialNotificationURL = dto.officialNotificationURL ?? current.officialNotificationURL
                    current.officialApplicationURL = dto.officialApplicationURL ?? current.officialApplicationURL
                    current.lastVerifiedDate = Date()
                    current.updatedAt = Date()
                    updated += 1
                    if let snapshot = profileSnapshot {
                        saveAssessment(for: current, snapshot: snapshot, profileUpdatedAt: profile?.updatedAt, context: context)
                    }
                }
            } else {
                let opportunity = Opportunity(
                    externalKey: key,
                    title: dto.title,
                    organisation: dto.organisation,
                    category: dto.category,
                    kind: dto.kind,
                    sector: dto.sector,
                    summary: dto.summary,
                    requiredMinQualification: dto.requiredMinQualification,
                    requiredSubjects: dto.requiredSubjects,
                    allowsFinalYear: dto.allowsFinalYear,
                    allowsAwaitingResults: dto.allowsAwaitingResults,
                    minAge: dto.minAge,
                    maxAge: dto.maxAge,
                    ageCutOffDate: dto.ageCutOffDate,
                    ageRelaxationNote: dto.ageRelaxationNote,
                    eligibleStates: dto.eligibleStates,
                    domicileRequired: dto.domicileRequired,
                    requiredSkills: dto.requiredSkills,
                    relatedInterests: dto.relatedInterests,
                    vacancyDetails: dto.vacancyDetails,
                    applicationStartDate: dto.applicationStartDate,
                    applicationEndDate: dto.applicationEndDate,
                    examinationDate: dto.examinationDate,
                    selectionStages: dto.selectionStages,
                    applicationFeeNote: dto.applicationFeeNote,
                    salaryNote: dto.salaryNote,
                    importantConditions: dto.importantConditions,
                    officialNotificationURL: dto.officialNotificationURL,
                    officialApplicationURL: dto.officialApplicationURL,
                    sourcePublicationDate: dto.sourcePublicationDate,
                    lastVerifiedDate: Date(),
                    verificationStatus: dto.verificationStatus,
                    isOfficialGovernmentSource: dto.isOfficialGovernmentSource
                )
                opportunity.source = source
                context.insert(opportunity)
                byKey[key] = opportunity
                added += 1

                if let snapshot = profileSnapshot {
                    saveAssessment(for: opportunity, snapshot: snapshot, profileUpdatedAt: profile?.updatedAt, context: context)
                }
            }
        }
        return (added, updated)
    }

    private func saveAssessment(
        for opportunity: Opportunity,
        snapshot: UserProfileSnapshot,
        profileUpdatedAt: Date?,
        context: ModelContext
    ) {
        let result = EligibilityEngine.evaluate(profile: snapshot, opportunity: opportunity.makeSnapshot())
        if let existing = opportunity.latestAssessment {
            existing.status = result.status
            existing.summary = result.summary
            existing.reasons = result.reasons
            existing.caveats = result.caveats
            existing.manualVerificationItems = result.manualVerificationItems
            existing.evaluatedProfileUpdatedAt = profileUpdatedAt
            existing.evaluatedAt = Date()
        } else {
            let assessment = EligibilityAssessment(
                status: result.status,
                summary: result.summary,
                reasons: result.reasons,
                caveats: result.caveats,
                manualVerificationItems: result.manualVerificationItems,
                evaluatedProfileUpdatedAt: profileUpdatedAt,
                evaluatedAt: Date()
            )
            assessment.opportunity = opportunity
            context.insert(assessment)
        }
    }
}
