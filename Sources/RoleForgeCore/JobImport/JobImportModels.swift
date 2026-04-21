import Foundation

public enum ImportedFieldConfidence: String, Hashable, Sendable {
    case confirmed
    case needsReview
    case partial

    public var title: String {
        switch self {
        case .confirmed:
            "Confirmed"
        case .needsReview:
            "Needs Review"
        case .partial:
            "Partial"
        }
    }
}

public struct ImportedJobAssessment: Hashable, Sendable {
    public var titleConfidence: ImportedFieldConfidence
    public var companyConfidence: ImportedFieldConfidence
    public var linkConfidence: ImportedFieldConfidence
    public var descriptionConfidence: ImportedFieldConfidence

    public init(
        titleConfidence: ImportedFieldConfidence,
        companyConfidence: ImportedFieldConfidence,
        linkConfidence: ImportedFieldConfidence,
        descriptionConfidence: ImportedFieldConfidence
    ) {
        self.titleConfidence = titleConfidence
        self.companyConfidence = companyConfidence
        self.linkConfidence = linkConfidence
        self.descriptionConfidence = descriptionConfidence
    }

    public var isWeakImport: Bool {
        descriptionConfidence != .confirmed
    }
}

public struct ImportedJobPosting: Hashable, Sendable {
    public enum Source: String, Hashable, Sendable {
        case linkedin
        case indeed
        case greenhouse

        public var title: String {
            switch self {
            case .linkedin:
                "LinkedIn"
            case .indeed:
                "Indeed"
            case .greenhouse:
                "Greenhouse"
            }
        }
    }

    public var source: Source
    public var sourceURL: URL
    public var company: String
    public var title: String
    public var location: String?
    public var cleanedDescription: String
    public var rawDescription: String?

    public init(
        source: Source,
        sourceURL: URL,
        company: String,
        title: String,
        location: String? = nil,
        cleanedDescription: String,
        rawDescription: String? = nil
    ) {
        self.source = source
        self.sourceURL = sourceURL
        self.company = company
        self.title = title
        self.location = location
        self.cleanedDescription = cleanedDescription
        self.rawDescription = rawDescription
    }

    public init(
        source: Source,
        sourceURLString: String,
        company: String,
        title: String,
        location: String? = nil,
        cleanedDescription: String,
        rawDescription: String? = nil
    ) {
        self.init(
            source: source,
            sourceURL: URL(string: sourceURLString)!,
            company: company,
            title: title,
            location: location,
            cleanedDescription: cleanedDescription,
            rawDescription: rawDescription
        )
    }
}

public extension ImportedJobPosting {
    var assessment: ImportedJobAssessment {
        ImportedJobAssessment(
            titleConfidence: confidence(for: title),
            companyConfidence: confidence(for: company),
            linkConfidence: .confirmed,
            descriptionConfidence: descriptionConfidence
        )
    }

    private var descriptionConfidence: ImportedFieldConfidence {
        let trimmed = cleanedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = trimmed.split(whereSeparator: \.isWhitespace).count

        if trimmed.count >= 500 || words >= 100 {
            return .confirmed
        }

        if trimmed.count >= 120 || words >= 25 {
            return .partial
        }

        return .needsReview
    }

    private func confidence(for value: String) -> ImportedFieldConfidence {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? .needsReview : .confirmed
    }
}

public struct ImportedFieldSet: Hashable, Sendable {
    public var title: Bool
    public var company: Bool
    public var link: Bool
    public var jobDescription: Bool

    public init(
        title: Bool = true,
        company: Bool = true,
        link: Bool = true,
        jobDescription: Bool = true
    ) {
        self.title = title
        self.company = company
        self.link = link
        self.jobDescription = jobDescription
    }
}

public enum JobImportError: LocalizedError, Hashable, Sendable {
    case unsupportedURL
    case blockedBySite(ImportedJobPosting.Source)
    case fetchFailed
    case parseFailed(ImportedJobPosting.Source)
    case emptyDescription(ImportedJobPosting.Source)

    public var errorDescription: String? {
        switch self {
        case .unsupportedURL:
            return "This job URL is not supported yet."
        case .blockedBySite(let source):
            return "\(source.title) blocked extraction for this posting."
        case .fetchFailed:
            return "RoleForge could not fetch the job posting."
        case .parseFailed(let source):
            return "RoleForge could not parse this \(source.title) posting."
        case .emptyDescription(let source):
            return "RoleForge found the \(source.title) posting, but the description was empty or incomplete."
        }
    }
}
