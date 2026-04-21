import Foundation

struct LinkedInJobParser: Sendable {
    func parse(html: String, url: URL) throws -> ImportedJobPosting {
        let metadata = extractJobPostingMetadata(from: html)

        let title = firstNonEmpty(
            metadata?.title,
            extractMetaContent(property: "og:title", html: html)
                .flatMap(cleanLinkedInTitle),
            extractElementText(className: "top-card-layout__title", html: html),
            extractElementText(className: "topcard__title", html: html),
            extractTitleFallback(html: html)
        )

        let company = firstNonEmpty(
            metadata?.company,
            extractElementText(className: "topcard__org-name-link", html: html),
            extractElementText(className: "topcard__flavor", html: html),
            extractElementText(className: "topcard__flavor-row", html: html)
                .flatMap(extractCompany(fromFlavorRow:))
        )

        let location = firstNonEmpty(
            metadata?.location,
            extractElementText(className: "topcard__flavor--bullet", html: html),
            extractElementText(className: "job-details-jobs-unified-top-card__bullet", html: html)
        )

        let rawDescription = firstNonEmpty(
            metadata?.rawDescription,
            extractElementHTML(className: "show-more-less-html__markup", html: html),
            extractElementHTML(className: "description__text", html: html),
            extractElementHTML(className: "jobs-description__content", html: html)
        )

        guard let title, title.isEmpty == false,
              let company, company.isEmpty == false else {
            throw JobImportError.parseFailed(.linkedin)
        }

        let cleanedDescription = cleanHTMLText(rawDescription ?? "")
        guard cleanedDescription.isEmpty == false else {
            throw JobImportError.emptyDescription(.linkedin)
        }

        return ImportedJobPosting(
            source: .linkedin,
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
            throw JobImportError.parseFailed(.linkedin)
        }

        return try parse(html: html, url: url)
    }

    private struct LinkedInMetadata: Decodable {
        var title: String?
        var description: String?
        var hiringOrganization: HiringOrganization?
        var jobLocation: JobLocation?

        struct HiringOrganization: Decodable {
            var name: String?
        }

        struct JobLocation: Decodable {
            var address: Address?

            struct Address: Decodable {
                var addressLocality: String?
                var addressRegion: String?
                var addressCountry: String?
            }
        }

        var company: String? {
            hiringOrganization?.name
        }

        var location: String? {
            let parts = [
                jobLocation?.address?.addressLocality,
                jobLocation?.address?.addressRegion
            ]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }

            if parts.isEmpty == false {
                return parts.joined(separator: ", ")
            }

            return jobLocation?.address?.addressCountry?.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        var rawDescription: String? {
            description
        }
    }

    private func extractJobPostingMetadata(from html: String) -> LinkedInMetadata? {
        let pattern = #"<script[^>]*type=["']application/ld\+json["'][^>]*>(.*?)</script>"#
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.caseInsensitive, .dotMatchesLineSeparators]
        ) else {
            return nil
        }

        let textRange = NSRange(html.startIndex..., in: html)
        for match in regex.matches(in: html, range: textRange) {
            guard match.numberOfRanges > 1,
                  let range = Range(match.range(at: 1), in: html) else {
                continue
            }

            let candidate = html[range].trimmingCharacters(in: .whitespacesAndNewlines)
            guard let data = candidate.data(using: .utf8) else { continue }

            if let metadata = decodeJobPostingMetadata(from: data) {
                return metadata
            }
        }

        return nil
    }

    private func decodeJobPostingMetadata(from data: Data) -> LinkedInMetadata? {
        if let metadata = try? JSONDecoder().decode(LinkedInMetadata.self, from: data),
           metadata.title != nil || metadata.company != nil || metadata.description != nil {
            return metadata
        }

        if let array = try? JSONDecoder().decode([LinkedInMetadata].self, from: data) {
            return array.first(where: { $0.title != nil || $0.company != nil || $0.description != nil })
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

    private func extractElementText(className: String, html: String) -> String? {
        extractElementHTML(className: className, html: html).map(cleanHTMLText)
    }

    private func extractElementHTML(className: String, html: String) -> String? {
        let escapedClass = NSRegularExpression.escapedPattern(for: className)
        let pattern = "<([a-zA-Z0-9]+)[^>]*class=[\"'][^\"']*\\b\(escapedClass)\\b[^\"']*[\"'][^>]*>(.*?)</\\1>"
        return firstCapture(in: html, pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
    }

    private func extractTitleFallback(html: String) -> String? {
        firstCapture(in: html, pattern: "<title>(.*?)</title>", options: [.caseInsensitive, .dotMatchesLineSeparators])
            .flatMap(cleanLinkedInTitle)
    }

    private func cleanLinkedInTitle(_ value: String) -> String? {
        let separators = [" | LinkedIn", " | Linkedin", " - LinkedIn", " | Professional networking"]
        let normalized = decodeHTMLEntities(value)
        for separator in separators {
            if normalized.contains(separator) {
                return trim(normalized.components(separatedBy: separator).first ?? normalized)
            }
        }

        return trim(normalized)
    }

    private func extractCompany(fromFlavorRow value: String) -> String? {
        normalizedLines(from: value)
            .first(where: { line in
                let lowercased = line.localizedLowercase
                return lowercased.contains("applicant") == false &&
                    lowercased.contains("employee") == false &&
                    lowercased.contains("ago") == false &&
                    line.rangeOfCharacter(from: .decimalDigits) == nil
            })
    }

    private func normalizedLines(from text: String) -> [String] {
        text
            .components(separatedBy: .newlines)
            .map(trim)
            .filter { $0.isEmpty == false }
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
            .first(where: { $0.isEmpty == false })
    }

    private func trim(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
