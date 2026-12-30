import Foundation

enum NetworkError: LocalizedError, Sendable, Equatable {
    case invalidURL
    case badStatusCode(Int)
    case emptyResponse
    case parsingFailed(String)
    case offline
    case unsupportedFeed

    var errorDescription: String? {
        switch self {
        case .invalidURL: "The source URL is invalid."
        case .badStatusCode(let code): "The server returned HTTP \(code)."
        case .emptyResponse: "The source returned no data."
        case .parsingFailed(let reason): "Could not parse source data: \(reason)"
        case .offline: "No internet connection. Showing saved offline data."
        case .unsupportedFeed: "This official portal does not provide a permitted machine-readable feed."
        }
    }
}

protocol HTTPFetching: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

struct URLSessionHTTPClient: HTTPFetching {
    let session: URLSession

    init(timeout: TimeInterval = 20) {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout * 1.5
        config.waitsForConnectivity = false
        config.httpAdditionalHeaders = [
            "User-Agent": "ExamAlert-iOS/1.0 (Independent recruitment notification reader)"
        ]
        self.session = URLSession(configuration: config)
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch let error as URLError {
            if error.code == .notConnectedToInternet || error.code == .networkConnectionLost || error.code == .dataNotAllowed {
                throw NetworkError.offline
            }
            throw error
        }
    }
}

enum NetworkClient {
    static func fetchData(from urlString: String, using client: any HTTPFetching = URLSessionHTTPClient()) async throws -> Data {
        guard let url = URL(string: urlString), let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" else {
            throw NetworkError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await client.data(for: request)
        if let httpResponse = response as? HTTPURLResponse, !(200..<300).contains(httpResponse.statusCode) {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }
        guard !data.isEmpty else {
            throw NetworkError.emptyResponse
        }
        return data
    }
}
