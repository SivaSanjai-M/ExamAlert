import Foundation

struct PublicWebNotice: Sendable, Equatable, Identifiable {
    var id: String { url }
    let title: String
    let url: String
}

/// Polite, non-aggressive parser for accessible static public HTML announcement pages.
/// Extracts only visible `<a href="...">` links matching recruitment/notification keywords or `.pdf`.
/// Never bypasses logins, CAPTCHAs, robots rules, or JS-protected pages.
enum PublicWebPageAnnouncementParser {
    private static let noticeKeywords: [String] = [
        "recruitment", "notification", "advertisement", "vacancy", "vacancies",
        "exam", "examination", "admit card", "hall ticket", "result",
        "apply", "application", "corrigendum", "selection", "notice", "post"
    ]

    static func parse(htmlData: Data, baseURL: URL) -> [PublicWebNotice] {
        guard let html = String(data: htmlData, encoding: .utf8)
            ?? String(data: htmlData, encoding: .isoLatin1) else {
            return []
        }

        // Detect obvious anti-bot / login gates and abort honestly
        let lower = html.lowercased()
        if lower.contains("captcha") && lower.contains("verify you are human") {
            return []
        }

        let pattern = #"<a\b[^>]*href\s*=\s*["']([^"'#]+)["'][^>]*>(.*?)</a>"#
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.caseInsensitive, .dotMatchesLineSeparators]
        ) else {
            return []
        }

        let nsHTML = html as NSString
        let matches = regex.matches(in: html, range: NSRange(location: 0, length: nsHTML.length))
        var seenURLs = Set<String>()
        var results: [PublicWebNotice] = []

        for match in matches {
            guard match.numberOfRanges >= 3 else { continue }
            let rawHref = nsHTML.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
            let rawText = nsHTML.substring(with: match.range(at: 2))
            let cleanTitle = decodeEntities(stripTags(rawText))
                .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard cleanTitle.count >= 12, cleanTitle.count <= 220 else { continue }
            guard !rawHref.lowercased().hasPrefix("javascript:"),
                  !rawHref.lowercased().hasPrefix("mailto:"),
                  !rawHref.lowercased().hasPrefix("tel:") else {
                continue
            }

            let isPDF = rawHref.lowercased().contains(".pdf")
            let titleLower = cleanTitle.lowercased()
            let hasKeyword = noticeKeywords.contains(where: { titleLower.contains($0) })
            guard isPDF || hasKeyword else { continue }

            guard let resolved = URL(string: rawHref, relativeTo: baseURL)?.absoluteURL else { continue }
            guard let scheme = resolved.scheme?.lowercased(), scheme == "https" || scheme == "http" else { continue }
            let urlString = resolved.absoluteString
            guard seenURLs.insert(urlString).inserted else { continue }

            results.append(PublicWebNotice(title: cleanTitle, url: urlString))
            if results.count >= 25 { break }
        }

        return results
    }

    private static func stripTags(_ input: String) -> String {
        input.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
    }

    private static func decodeEntities(_ input: String) -> String {
        input
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
    }
}

/// Best-effort provider for accessible static public recruitment web pages.
/// Falls back cleanly to `.manualPortalRequired` when a page is JS-rendered, blocked, or yields no notices.
struct PublicWebPageProvider: OpportunityDataProvider {
    let providerKey: String
    let displayName: String
    let category: OpportunityCategory
    let sector: OpportunitySector
    let officialPortalURL: String
    let feedSupport: SourceFeedSupport = .publicWebPage
    let isGovernment: Bool

    func fetchOpportunities(using client: any HTTPFetching) async -> ProviderFetchResult {
        let now = Date()
        guard let baseURL = URL(string: officialPortalURL) else {
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: [],
                outcome: .manualPortalRequired(portalURL: officialPortalURL)
            )
        }

        do {
            let data = try await NetworkClient.fetchData(from: officialPortalURL, using: client)
            let notices = PublicWebPageAnnouncementParser.parse(htmlData: data, baseURL: baseURL)
            if notices.isEmpty {
                return ProviderFetchResult(
                    providerKey: providerKey,
                    providerName: displayName,
                    officialPortalURL: officialPortalURL,
                    checkedAt: now,
                    opportunities: [],
                    outcome: .manualPortalRequired(portalURL: officialPortalURL)
                )
            }

            let dtos = notices.map { notice in
                DiscoveredOpportunityDTO(
                    externalID: notice.url,
                    title: notice.title,
                    organisation: displayName,
                    category: category,
                    kind: category == .competitiveExamination ? .examination : .directVacancy,
                    sector: sector,
                    summary: "Detected link on official public page. Open the official notification to confirm eligibility and dates.",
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
                    officialNotificationURL: notice.url,
                    officialApplicationURL: officialPortalURL,
                    sourcePublicationDate: nil,
                    verificationStatus: .unverified,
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
        } catch let error as NetworkError {
            if error == .offline {
                return ProviderFetchResult(
                    providerKey: providerKey,
                    providerName: displayName,
                    officialPortalURL: officialPortalURL,
                    checkedAt: now,
                    opportunities: [],
                    outcome: .failed(message: error.localizedDescription)
                )
            }
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: [],
                outcome: .manualPortalRequired(portalURL: officialPortalURL)
            )
        } catch {
            return ProviderFetchResult(
                providerKey: providerKey,
                providerName: displayName,
                officialPortalURL: officialPortalURL,
                checkedAt: now,
                opportunities: [],
                outcome: .manualPortalRequired(portalURL: officialPortalURL)
            )
        }
    }
}
