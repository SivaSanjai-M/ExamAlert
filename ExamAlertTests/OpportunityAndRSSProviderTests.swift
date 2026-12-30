import XCTest
import SwiftData
@testable import ExamAlert

final class OpportunityAndRSSProviderTests: XCTestCase {
    func testRSSParserParsesValidFeed() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
          <channel>
            <title>Test Official Feed</title>
            <item>
              <title>Sample Recruitment Notice</title>
              <link>https://example.gov.in/notice/1</link>
              <guid>notice-1</guid>
              <description><![CDATA[<p>Notification details here.</p>]]></description>
              <pubDate>Mon, 28 Dec 2026 10:00:00 +0000</pubDate>
            </item>
          </channel>
        </rss>
        """
        let items = try RSSFeedParser.parse(data: Data(xml.utf8))
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].title, "Sample Recruitment Notice")
        XCTAssertEqual(items[0].guid, "notice-1")
        XCTAssertEqual(items[0].summary, "Notification details here.")
        XCTAssertNotNil(items[0].publishedDate)
    }

    func testRSSParserThrowsOnInvalidXML() {
        let badXML = Data("<rss><broken>".utf8)
        XCTAssertThrowsError(try RSSFeedParser.parse(data: badXML))
    }

    func testJSONFeedDecoding() throws {
        let json = """
        {
          "sourceName": "Test Feed",
          "items": [
            {
              "externalID": "ext-101",
              "title": "Graduate Trainee Assessment",
              "organisation": "Test Org",
              "category": "corporate_recruitment",
              "kind": "aptitude_assessment",
              "sector": "Corporate Recruitment Exams",
              "summary": "Entry-level assessment.",
              "requiredSubjects": [],
              "eligibleStates": ["All India"],
              "requiredSkills": ["Logical reasoning"],
              "relatedInterests": ["IT"],
              "selectionStages": ["Online Test", "Interview"],
              "importantConditions": [],
              "verificationStatus": "Feed Imported (Verify PDF)",
              "isOfficialGovernmentSource": false
            }
          ]
        }
        """
        let items = try DiscoveredOpportunityDTO.decodeFeed(from: Data(json.utf8))
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.externalID, "ext-101")
        XCTAssertEqual(items.first?.category, .corporateRecruitment)
    }

    @MainActor
    func testOpportunityDeduplicationOnMerge() throws {
        let container = PersistenceController.makeContainer(inMemory: true)
        let context = container.mainContext
        let service = OpportunityDiscoveryService()

        let dto = DiscoveredOpportunityDTO(
            externalID: "dup-1",
            title: "Original Title",
            organisation: "Test Board",
            category: .governmentRecruitment,
            kind: .examination,
            sector: .centralGovernment,
            summary: "Summary",
            requiredMinQualification: .undergraduate,
            requiredSubjects: [],
            allowsFinalYear: nil,
            allowsAwaitingResults: nil,
            minAge: 18,
            maxAge: 30,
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
            officialNotificationURL: nil,
            officialApplicationURL: nil,
            sourcePublicationDate: nil,
            verificationStatus: .feedImported,
            isOfficialGovernmentSource: true
        )

        let first = service.mergeOpportunities([dto], source: nil, context: context, profile: nil)
        XCTAssertEqual(first.added, 1)
        XCTAssertEqual(first.updated, 0)

        // Merging exact same DTO should neither add duplicate nor falsely mark updated
        let second = service.mergeOpportunities([dto], source: nil, context: context, profile: nil)
        XCTAssertEqual(second.added, 0)
        XCTAssertEqual(second.updated, 0)

        let all = try context.fetch(FetchDescriptor<Opportunity>())
        XCTAssertEqual(all.count, 1)
    }
}
