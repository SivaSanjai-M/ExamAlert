import Foundation

struct ParsedFeedItem: Sendable, Equatable, Identifiable {
    var id: String { guid ?? link ?? title }
    var title: String
    var summary: String
    var link: String?
    var guid: String?
    var publishedDate: Date?
}

/// Lightweight, standards-compliant RSS 2.0 and Atom parser using Foundation's XMLParser.
final class RSSFeedParser: NSObject, XMLParserDelegate {
    private var items: [ParsedFeedItem] = []
    private var currentElement = ""
    private var currentTitle = ""
    private var currentSummary = ""
    private var currentLink = ""
    private var currentGUID = ""
    private var currentPubDate = ""
    private var insideEntry = false
    private var parseError: Error?

    static func parse(data: Data) throws -> [ParsedFeedItem] {
        let handler = RSSFeedParser()
        let parser = XMLParser(data: data)
        parser.delegate = handler
        parser.shouldResolveExternalEntities = false
        let success = parser.parse()
        if !success {
            let description = handler.parseError?.localizedDescription
                ?? parser.parserError?.localizedDescription
                ?? "Invalid XML feed"
            throw NetworkError.parsingFailed(description)
        }
        return handler.items
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        let tag = elementName.lowercased()
        currentElement = tag

        if tag == "item" || tag == "entry" {
            insideEntry = true
            currentTitle = ""
            currentSummary = ""
            currentLink = ""
            currentGUID = ""
            currentPubDate = ""
        } else if insideEntry && tag == "link", let href = attributeDict["href"], !href.isEmpty {
            currentLink = href
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard insideEntry else { return }
        switch currentElement {
        case "title": currentTitle += string
        case "description", "summary", "content": currentSummary += string
        case "link": currentLink += string
        case "guid", "id": currentGUID += string
        case "pubdate", "published", "updated": currentPubDate += string
        default: break
        }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        let tag = elementName.lowercased()
        if tag == "item" || tag == "entry" {
            insideEntry = false
            let title = clean(currentTitle)
            guard !title.isEmpty else { return }
            let item = ParsedFeedItem(
                title: title,
                summary: stripHTML(clean(currentSummary)),
                link: cleanOptional(currentLink),
                guid: cleanOptional(currentGUID),
                publishedDate: parseFeedDate(clean(currentPubDate))
            )
            items.append(item)
        }
        currentElement = ""
    }

    func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        self.parseError = parseError
    }

    private func clean(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }

    private func cleanOptional(_ value: String) -> String? {
        let trimmed = clean(value)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func stripHTML(_ value: String) -> String {
        value.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseFeedDate(_ string: String) -> Date? {
        guard !string.isEmpty else { return nil }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: string) { return date }
        iso.formatOptions = [.withInternetDateTime]
        if let date = iso.date(from: string) { return date }

        let formats = [
            "EEE, dd MMM yyyy HH:mm:ss Z",
            "EEE, dd MMM yyyy HH:mm:ss zzz",
            "dd MMM yyyy HH:mm:ss Z",
            "yyyy-MM-dd"
        ]
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        for format in formats {
            formatter.dateFormat = format
            if let date = formatter.date(from: string) { return date }
        }
        return nil
    }
}
