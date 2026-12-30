import XCTest
@testable import ExamAlert

final class QuickNoticeAndWebParserTests: XCTestCase {
    func testPublicWebPageParserExtractsRecruitmentLinks() {
        let html = """
        <html><body>
          <a href="/about">About Us Page</a>
          <a href="/notices/cgl_2026_notification.pdf">Combined Graduate Level Examination Notification 2026</a>
          <a href="https://example.gov.in/recruitment/je">Junior Engineer Recruitment Advertisement</a>
          <a href="javascript:void(0)">Ignore JS Recruitment Link</a>
        </body></html>
        """
        let baseURL = URL(string: "https://example.gov.in")!
        let notices = PublicWebPageAnnouncementParser.parse(htmlData: Data(html.utf8), baseURL: baseURL)

        XCTAssertEqual(notices.count, 2)
        XCTAssertEqual(notices[0].url, "https://example.gov.in/notices/cgl_2026_notification.pdf")
        XCTAssertEqual(notices[1].url, "https://example.gov.in/recruitment/je")
    }

    func testPublicWebPageParserBacksOffOnCaptchaPage() {
        let html = "<html><body><h1>Please verify you are human</h1><div class='captcha'>Check</div><a href='/recruitment.pdf'>Recruitment Notification PDF</a></body></html>"
        let baseURL = URL(string: "https://example.gov.in")!
        let notices = PublicWebPageAnnouncementParser.parse(htmlData: Data(html.utf8), baseURL: baseURL)
        XCTAssertTrue(notices.isEmpty)
    }

    func testQuickNoticeParserExtractsKeyFields() {
        let raw = """
        SSC Combined Graduate Level Examination 2026
        Qualification: Bachelor's degree from a recognised university. Final year students may apply.
        Age limit: 18-30 years. Last date: 25/02/2027.
        Official notice: https://ssc.gov.in/notice.pdf
        """
        let extracted = QuickNoticeParser.extract(from: raw)
        XCTAssertEqual(extracted.title, "SSC Combined Graduate Level Examination 2026")
        XCTAssertEqual(extracted.organisation, "SSC")
        XCTAssertEqual(extracted.minQualification, .undergraduate)
        XCTAssertEqual(extracted.allowsFinalYear, true)
        XCTAssertEqual(extracted.minAge, 18)
        XCTAssertEqual(extracted.maxAge, 30)
        XCTAssertNotNil(extracted.closingDate)
        XCTAssertEqual(extracted.url, "https://ssc.gov.in/notice.pdf")
    }

    func testQuickNoticeParserDoesNotFalseMatchITISubstring() {
        let raw = "Positions open for 10th pass candidates meeting all conditions."
        let extracted = QuickNoticeParser.extract(from: raw)
        XCTAssertEqual(extracted.minQualification, .tenthPass)
    }

    func testQuickNoticeParserMatchesStandaloneITI() {
        let raw = "Recruitment for Technician (ITI Trade Certificate required). Age: 18-28 years."
        let extracted = QuickNoticeParser.extract(from: raw)
        XCTAssertEqual(extracted.minQualification, .iti)
        XCTAssertEqual(extracted.minAge, 18)
        XCTAssertEqual(extracted.maxAge, 28)
    }
}
