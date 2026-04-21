import Foundation

struct IndeedJobParser: Sendable {
    func parse(html: String, url: URL) throws -> ImportedJobPosting {
        let title = firstNonEmpty(
            extractElementText(tagName: "h1", html: html),
            extractMetaContent(property: "og:title", html: html)
                .flatMap { splitTitleAndCompany(from: $0).title },
            extractTitleFallback(html: html)
        )

        let company = firstNonEmpty(
            extractCompanyFromText(html: html),
            extractMetaContent(property: "og:title", html: html)
                .flatMap { splitTitleAndCompany(from: $0).company }
        )

        let rawDescription = firstNonEmpty(
            extractSectionHTML(heading: "Full job description", html: html),
            extractElementHTML(className: "jobsearch-JobComponent-description", html: html),
            extractElementHTML(className: "jobsearch-jobDescriptionText", html: html)
        )

        guard let title, title.isEmpty == false,
              let company, company.isEmpty == false else {
            throw JobImportError.parseFailed(.indeed)
        }

        let cleanedDescription = cleanHTMLText(rawDescription ?? "")
        guard cleanedDescription.isEmpty == false else {
            throw JobImportError.emptyDescription(.indeed)
        }

        return ImportedJobPosting(
            source: .indeed,
            sourceURL: url,
            company: company,
            title: title,
            cleanedDescription: cleanedDescription,
            rawDescription: rawDescription
        )
    }

    func parse(html: String, urlString: String) throws -> ImportedJobPosting {
        guard let url = URL(string: urlString) else {
            throw JobImportError.parseFailed(.indeed)
        }

        return try parse(html: html, url: url)
    }

    private func extractCompanyFromText(html: String) -> String? {
        let text = cleanHTMLText(html)
        let lines = normalizedLines(from: text)

        guard let title = lines.first(where: { $0.isEmpty == false }),
              let titleIndex = lines.firstIndex(of: title) else {
            return nil
        }

        let candidates = lines.dropFirst(titleIndex + 1)
        for candidate in candidates {
            if isCompanyLine(candidate) {
                return candidate
            }
            if isStopLine(candidate) {
                break
            }
        }

        return nil
    }

    private func isCompanyLine(_ line: String) -> Bool {
        let lowercased = line.localizedLowercase
        if lowercased.hasPrefix("$") || lowercased.contains(" a year") || lowercased.contains(" an hour") {
            return false
        }
        if lowercased.contains("remote") || lowercased.contains("hybrid") {
            return false
        }
        if lowercased.hasPrefix("job details") || lowercased.hasPrefix("profile insights") {
            return false
        }
        if lowercased.contains(",") && lowercased.rangeOfCharacter(from: .decimalDigits) != nil {
            return false
        }
        return line.count >= 2
    }

    private func isStopLine(_ line: String) -> Bool {
        let lowercased = line.localizedLowercase
        return lowercased.hasPrefix("job details") || lowercased.hasPrefix("profile insights")
    }

    private func normalizedLines(from text: String) -> [String] {
        text
            .components(separatedBy: .newlines)
            .map(trim)
            .filter { !$0.isEmpty }
    }

    private func extractSectionHTML(heading: String, html: String) -> String? {
        let escapedHeading = NSRegularExpression.escapedPattern(for: heading)
        let patterns = [
            "<h[1-6][^>]*>\\s*\(escapedHeading)\\s*</h[1-6]>(.*?)(?:<h[1-6][^>]*>|</main>|</body>)",
            ">\(escapedHeading)<(.*?)(?:Company and salary information|Career Guide articles|If you require alternative methods of application)"
        ]

        for pattern in patterns {
            if let match = firstCapture(in: html, pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) {
                return match
            }
        }

        return nil
    }

    private func extractMetaContent(property: String, html: String) -> String? {
        extractMetaContent(attributeLabel: "property", attributeValue: property, html: html)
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

    private func extractElementText(tagName: String, html: String) -> String? {
        let pattern = "<\(tagName)[^>]*>(.*?)</\(tagName)>"
        return firstCapture(in: html, pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
            .map(cleanHTMLText)
    }

    private func extractElementHTML(className: String, html: String) -> String? {
        let escapedClass = NSRegularExpression.escapedPattern(for: className)
        let pattern = "<([a-zA-Z0-9]+)[^>]*class=[\"'][^\"']*\\b\(escapedClass)\\b[^\"']*[\"'][^>]*>(.*?)</\\1>"
        return firstCapture(in: html, pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
    }

    private func extractTitleFallback(html: String) -> String? {
        firstCapture(in: html, pattern: "<title>(.*?)</title>", options: [.caseInsensitive, .dotMatchesLineSeparators])
            .flatMap { splitTitleAndCompany(from: $0).title ?? trim($0) }
    }

    private func splitTitleAndCompany(from value: String) -> (title: String?, company: String?) {
        let separators = [" - ", " | ", " at "]
        for separator in separators {
            let parts = value.components(separatedBy: separator).map(trim)
            if parts.count >= 2 {
                return (parts[0], parts[1])
            }
        }
        return (trim(value), nil)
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
