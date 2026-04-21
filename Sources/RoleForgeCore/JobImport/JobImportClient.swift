import Foundation

public protocol JobImportClient: Sendable {
    func importPosting(from url: URL) async throws -> ImportedJobPosting
}

public enum JobImportProviderDetector {
    public static func detect(url: URL) -> ImportedJobPosting.Source? {
        detect(host: url.host, path: url.path)
    }

    static func detect(host: String?, path: String) -> ImportedJobPosting.Source? {
        guard let host = host?.lowercased() else { return nil }
        let path = path.lowercased()

        if isLinkedIn(host: host, path: path) {
            return .linkedin
        }

        if isIndeed(host: host, path: path) {
            return .indeed
        }

        if isGreenhouse(host: host, path: path) {
            return .greenhouse
        }

        return nil
    }

    private static func isLinkedIn(host: String, path: String) -> Bool {
        host.contains("linkedin.com") && path.contains("/jobs/view")
    }

    private static func isIndeed(host: String, path: String) -> Bool {
        host.contains("indeed.") && (path.contains("/viewjob") || path.contains("/jobs"))
    }

    private static func isGreenhouse(host: String, path: String) -> Bool {
        host == "boards.greenhouse.io" || host.hasSuffix(".greenhouse.io") || path.contains("/jobs/")
    }
}

public struct HTMLJobImporter: JobImportClient, Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func importPosting(from url: URL) async throws -> ImportedJobPosting {
        guard let source = JobImportProviderDetector.detect(url: url) else {
            throw JobImportError.unsupportedURL
        }

        switch source {
        case .greenhouse:
            let html = try await fetchHTML(from: url)
            return try GreenhouseJobParser().parse(html: html, url: url)
        case .indeed:
            let html = try await fetchHTML(from: url)
            return try IndeedJobParser().parse(html: html, url: url)
        case .linkedin:
            let html = try await fetchHTML(from: url)
            return try LinkedInJobParser().parse(html: html, url: url)
        }
    }

    private func fetchHTML(from url: URL) async throws -> String {
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue(
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw JobImportError.fetchFailed
        }

        if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
            if let source = JobImportProviderDetector.detect(url: url) {
                throw JobImportError.blockedBySite(source)
            }
            throw JobImportError.fetchFailed
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw JobImportError.fetchFailed
        }

        guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .unicode) else {
            throw JobImportError.fetchFailed
        }

        return html
    }
}
