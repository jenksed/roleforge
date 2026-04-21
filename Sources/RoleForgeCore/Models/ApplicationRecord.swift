import Foundation

public struct ApplicationRecord: Identifiable, Hashable, Codable, Sendable {
    public struct TimelineMetadata: Hashable, Codable, Sendable {
        public var createdAt: Date
        public var appliedAt: Date?
        public var interviewAt: Date?
        public var offerAt: Date?
        public var closedAt: Date?

        public init(
            createdAt: Date = .now,
            appliedAt: Date? = nil,
            interviewAt: Date? = nil,
            offerAt: Date? = nil,
            closedAt: Date? = nil
        ) {
            self.createdAt = createdAt
            self.appliedAt = appliedAt
            self.interviewAt = interviewAt
            self.offerAt = offerAt
            self.closedAt = closedAt
        }
    }

    public struct ApplicationAttachment: Identifiable, Hashable, Codable, Sendable {
        public var id: UUID
        public var originalFileName: String
        public var storedFileName: String
        public var importedAt: Date

        public init(
            id: UUID = UUID(),
            originalFileName: String,
            storedFileName: String,
            importedAt: Date = .now
        ) {
            self.id = id
            self.originalFileName = originalFileName
            self.storedFileName = storedFileName
            self.importedAt = importedAt
        }
    }

    public struct CoverLetterVersion: Identifiable, Hashable, Codable, Sendable {
        public var id: UUID
        public var body: String
        public var rationale: String
        public var citations: [String: UUID]
        public var createdAt: Date

        public init(
            id: UUID = UUID(),
            body: String,
            rationale: String,
            citations: [String: UUID] = [:],
            createdAt: Date = .now
        ) {
            self.id = id
            self.body = body
            self.rationale = rationale
            self.citations = citations
            self.createdAt = createdAt
        }
    }

    public var id: UUID
    public var company: String
    public var title: String
    public var link: String
    public var jobDescription: String
    public var notes: String
    public var status: ApplicationStatus
    public var personaID: UUID?
    public var appliedTemplateID: UUID?
    public var extractedKeywords: [String]
    public var coverLetterDraft: String
    public var coverLetterRationale: String
    public var coverLetterCitations: [String: UUID]
    public var coverLetterVersions: [CoverLetterVersion]
    public var attachments: [ApplicationAttachment]
    public var timeline: TimelineMetadata
    public var isArchived: Bool
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        company: String,
        title: String,
        link: String = "",
        jobDescription: String = "",
        notes: String = "",
        status: ApplicationStatus,
        personaID: UUID? = nil,
        appliedTemplateID: UUID? = nil,
        extractedKeywords: [String] = [],
        coverLetterDraft: String = "",
        coverLetterRationale: String = "",
        coverLetterCitations: [String: UUID] = [:],
        coverLetterVersions: [CoverLetterVersion] = [],
        attachments: [ApplicationAttachment] = [],
        timeline: TimelineMetadata? = nil,
        isArchived: Bool = false,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.company = company
        self.title = title
        self.link = link
        self.jobDescription = jobDescription
        self.notes = notes
        self.status = status
        self.personaID = personaID
        self.appliedTemplateID = appliedTemplateID
        self.extractedKeywords = extractedKeywords
        self.coverLetterDraft = coverLetterDraft
        self.coverLetterRationale = coverLetterRationale
        self.coverLetterCitations = coverLetterCitations
        self.coverLetterVersions = coverLetterVersions
        self.attachments = attachments
        self.timeline = timeline ?? TimelineMetadata(createdAt: updatedAt)
        self.isArchived = isArchived
        self.updatedAt = updatedAt
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case company
        case title
        case link
        case jobDescription
        case notes
        case status
        case personaID
        case appliedTemplateID
        case extractedKeywords
        case coverLetterDraft
        case coverLetterRationale
        case coverLetterCitations
        case coverLetterVersions
        case attachments
        case timeline
        case isArchived
        case updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        company = try container.decode(String.self, forKey: .company)
        title = try container.decode(String.self, forKey: .title)
        link = try container.decodeIfPresent(String.self, forKey: .link) ?? ""
        jobDescription = try container.decodeIfPresent(String.self, forKey: .jobDescription) ?? ""
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
        status = try container.decode(ApplicationStatus.self, forKey: .status)
        personaID = try container.decodeIfPresent(UUID.self, forKey: .personaID)
        appliedTemplateID = try container.decodeIfPresent(UUID.self, forKey: .appliedTemplateID)
        extractedKeywords = try container.decodeIfPresent([String].self, forKey: .extractedKeywords) ?? []
        coverLetterDraft = try container.decodeIfPresent(String.self, forKey: .coverLetterDraft) ?? ""
        coverLetterRationale = try container.decodeIfPresent(String.self, forKey: .coverLetterRationale) ?? ""
        coverLetterCitations = try container.decodeIfPresent([String: UUID].self, forKey: .coverLetterCitations) ?? [:]
        coverLetterVersions = try container.decodeIfPresent([CoverLetterVersion].self, forKey: .coverLetterVersions) ?? []
        attachments = try container.decodeIfPresent([ApplicationAttachment].self, forKey: .attachments) ?? []
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .now
        timeline = try container.decodeIfPresent(TimelineMetadata.self, forKey: .timeline) ?? TimelineMetadata(createdAt: updatedAt)
        isArchived = try container.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
    }

    public var hasPlaceholderCompany: Bool {
        let trimmed = company.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || trimmed == "New Company"
    }

    public var hasPlaceholderTitle: Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || trimmed == "Target Role"
    }

    public mutating func updateStatus(_ newStatus: ApplicationStatus, at date: Date = .now) {
        status = newStatus

        switch newStatus {
        case .applied:
            if timeline.appliedAt == nil {
                timeline.appliedAt = date
            }
        case .interview:
            if timeline.appliedAt == nil {
                timeline.appliedAt = date
            }
            if timeline.interviewAt == nil {
                timeline.interviewAt = date
            }
        case .offer:
            if timeline.appliedAt == nil {
                timeline.appliedAt = date
            }
            if timeline.interviewAt == nil {
                timeline.interviewAt = date
            }
            if timeline.offerAt == nil {
                timeline.offerAt = date
            }
        case .closed:
            if timeline.closedAt == nil {
                timeline.closedAt = date
            }
        case .prospect, .drafting, .readyToApply:
            break
        }

        updatedAt = date
    }
}

public enum ApplicationStatus: String, CaseIterable, Identifiable, Hashable, Codable, Sendable {
    case prospect
    case drafting
    case readyToApply
    case applied
    case interview
    case offer
    case closed

    public var id: Self { self }

    public var title: String {
        switch self {
        case .prospect:
            "Prospect"
        case .drafting:
            "Drafting"
        case .readyToApply:
            "Ready"
        case .applied:
            "Applied"
        case .interview:
            "Interview"
        case .offer:
            "Offer"
        case .closed:
            "Closed"
        }
    }
}
