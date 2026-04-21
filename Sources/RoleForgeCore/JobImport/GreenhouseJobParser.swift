import Foundation

struct GreenhouseJobParser: Sendable {
    func parse(html: String, url: URL) throws -> ImportedJobPosting {
        let title = firstNonEmpty(
            extractMetaContent(property: "og:title", html: html)
                .flatMap { splitTitleAndCompany(from: $0).title },
            extractElementText(className: "app-title", html: html),
            extractTitleFallback(html: html)
        )

        let company = firstNonEmpty(
            extractMetaContent(property: "og:title", html: html)
                .flatMap { splitTitleAndCompany(from: $0).company },
            extractMetaContent(name: "twitter:text:company", html: html),
            companyFromHost(url: url)
        )

        let location = firstNonEmpty(
            extractElementText(className: "location", html: html),
            extractElementText(className: "location-name", html: html)
        )

        let rawDescription = firstNonEmpty(
            extractElementHTML(className: "content", html: html),
            extractElementHTML(className: "section-wrapper", html: html),
            extractElementHTML(className: "job-post", html: html)
        )

        guard let title, title.isEmpty == false,
              let company, company.isEmpty == false else {
            throw JobImportError.parseFailed(.greenhouse)
        }

        let cleanedDescription = cleanHTMLText(rawDescription ?? "")
        guard cleanedDescription.isEmpty == false else {
            throw JobImportError.emptyDescription(.greenhouse)
        }

        return ImportedJobPosting(
            source: .greenhouse,
            sourceURL: url,
            company: company,
            title: title,
            location: location,
            cleanedDescription: cleanedDescription,
            rawDescription: rawDescription
        )
    }

    func parse(html: String, urlString: String) throws -> ImportedJobPosting {
        guard let url = URL(string: urlString) else {
            throw JobImportError.parseFailed(.greenhouse)
        }

        return try parse(html: html, url: url)
    }

    private func extractMetaContent(property: String, html: String) -> String? {
        extractMetaContent(attributeLabel: "property", attributeValue: property, html: html)
    }

    private func extractMetaContent(name: String, html: String) -> String? {
        extractMetaContent(attributeLabel: "name", attributeValue: name, html: html)
    }

    private func extractMetaContent(attributeLabel: String, attributeValue: String, html: String) -> String? {
        let escapedValue = NSRegularExpression.escapedPattern(for: attributeValue)
        let patterns = [
            "<meta[^>]*\(attributeLabel)=[\"']\(escapedValue)[\"'][^>]*content=[\"']([^\"']+)[\"'][^>]*>",
            "<meta[^>]*content=[\"']([^\"']+)[\"'][^>]*\(attributeLabel)=[\"']\(escapedValue)[\"'][^>]*>"
        ]

        for pattern in patterns {
            if let match = firstCapture(in: html, pattern: pattern) {
                return decodeHTMLEntities(match)
            }
        }

        return nil
    }

    private func splitTitleAndCompany(from value: String) -> (title: String?, company: String?) {
        let separators = [" at ", " - ", " | "]
        for separator in separators {
            let parts = value.components(separatedBy: separator).map(trim)
            if parts.count >= 2 {
                return (parts[0], parts[1])
            }
        }
        return (trim(value), nil)
    }

    private func extractElementText(className: String, html: String) -> String? {
        extractElementHTML(className: className, html: html).map(cleanHTMLText)
    }

    private func extractElementHTML(className: String, html: String) -> String? {
        let escapedClass = NSRegularExpression.escapedPattern(for: className)
        let pattern = "<([a-zA-Z0-9]+)[^>]*class=[\"'][^\"']*\\b\(escapedClass)\\b[^\"']*[\"'][^>]*>(.*?)</\\1>"
        return firstCapture(in: html, pattern: pattern, options: [.dotMatchesLineSeparators])
    }

    private func extractTitleFallback(html: String) -> String? {
        firstCapture(in: html, pattern: "<title>(.*?)</title>", options: [.dotMatchesLineSeparators])
            .flatMap { splitTitleAndCompany(from: $0).title }
            .map(trim)
    }

    private func companyFromHost(url: URL) -> String? {
        guard let host = url.host?.lowercased() else { return nil }
        if host == "boards.greenhouse.io" {
            let components = url.pathComponents.filter { $0 != "/" }
            return components.first.map { trim($0.replacingOccurrences(of: "-", with: " ").capitalized) }
        }

        let prefix = host.components(separatedBy: ".").first
        return prefix.map { trim($0.replacingOccurrences(of: "-", with: " ").capitalized) }
    }

    private func cleanHTMLText(_ html: String) -> String {
        var text = html
        let replacements = [
            ("<br\\s*/?>", "\n"),
            ("</p>", "\n\n"),
            ("</li>", "\n"),
            ("<li[^>]*>", "• "),
            ("<[^>]+>", " ")
        ]

        for (pattern, replacement) in replacements {
            text = text.replacingOccurrences(
                of: pattern,
                with: replacement,
                options: [.regularExpression, .caseInsensitive]
            )
        }

        text = decodeHTMLEntities(text)
        text = text.replacingOccurrences(of: "\r", with: "\n")
        text = text.replacingOccurrences(of: "[ \t]+", with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: "\n{3,}", with: "\n\n", options: .regularExpression)

        return trim(text)
    }

    private func decodeHTMLEntities(_ text: String) -> String {
        let attributed = try? NSAttributedString(
            data: Data(text.utf8),
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
        )

        return attributed?.string ?? text
    }

    private func firstCapture(
        in text: String,
        pattern: String,
        options: NSRegularExpression.Options = [.caseInsensitive]
    ) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: options),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: text) else {
            return nil
        }

        return String(text[range])
    }

    private func firstNonEmpty(_ values: String?...) -> String? {
        values
            .compactMap { $0 }
            .map(trim)
            .first(where: { !$0.isEmpty })
    }

    private func trim(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
