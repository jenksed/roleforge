import Foundation

public struct Persona: Identifiable, Hashable, Codable, Sendable {
    public var id: UUID
    public var name: String
    public var headline: String
    public var summary: String
    public var keywords: [String]
    public var targetIndustries: [String]
    public var targetSeniority: String
    public var isArchived: Bool
    public var bullets: [AchievementBullet]
    public var resumeVersions: [ResumeVersion]

    // V3 - Persona Engine
    public var valueProposition: String
    public var coreNarrative: String
    public var tonePreferences: String
    public var hasSeenPositioningNudge: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        headline: String,
        summary: String,
        keywords: [String] = [],
        targetIndustries: [String] = [],
        targetSeniority: String = "",
        isArchived: Bool = false,
        bullets: [AchievementBullet] = [],
        resumeVersions: [ResumeVersion] = [],
        valueProposition: String = "",
        coreNarrative: String = "",
        tonePreferences: String = "",
        hasSeenPositioningNudge: Bool = false
    ) {
        self.id = id
        self.name = name
        self.headline = headline
        self.summary = summary
        self.keywords = keywords
        self.targetIndustries = targetIndustries
        self.targetSeniority = targetSeniority
        self.isArchived = isArchived
        self.bullets = bullets
        self.resumeVersions = resumeVersions
        self.valueProposition = valueProposition
        self.coreNarrative = coreNarrative
        self.tonePreferences = tonePreferences
        self.hasSeenPositioningNudge = hasSeenPositioningNudge
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case headline
        case summary
        case keywords
        case targetIndustries
        case targetSeniority
        case isArchived
        case bullets
        case resumeVersions
        case valueProposition
        case coreNarrative
        case tonePreferences
        case hasSeenPositioningNudge
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        headline = try container.decode(String.self, forKey: .headline)
        summary = try container.decodeIfPresent(String.self, forKey: .summary) ?? ""
        keywords = try container.decodeIfPresent([String].self, forKey: .keywords) ?? []
        targetIndustries = try container.decodeIfPresent([String].self, forKey: .targetIndustries) ?? []
        targetSeniority = try container.decodeIfPresent(String.self, forKey: .targetSeniority) ?? ""
        isArchived = try container.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        bullets = try container.decodeIfPresent([AchievementBullet].self, forKey: .bullets) ?? []
        resumeVersions = try container.decodeIfPresent([ResumeVersion].self, forKey: .resumeVersions) ?? []
        valueProposition = try container.decodeIfPresent(String.self, forKey: .valueProposition) ?? ""
        coreNarrative = try container.decodeIfPresent(String.self, forKey: .coreNarrative) ?? ""
        tonePreferences = try container.decodeIfPresent(String.self, forKey: .tonePreferences) ?? ""
        hasSeenPositioningNudge = try container.decodeIfPresent(Bool.self, forKey: .hasSeenPositioningNudge) ?? false
    }
}

public struct AchievementBullet: Identifiable, Hashable, Codable, Sendable {
    public var id: UUID
    public var text: String
    public var tags: [String]

    public init(id: UUID = UUID(), text: String, tags: [String] = []) {
        self.id = id
        self.text = text
        self.tags = tags
    }
}

public struct ResumeVersion: Identifiable, Hashable, Codable, Sendable {
    public struct StructuredProfile: Codable, Hashable, Sendable {
        public var experiences: [DistilledExperience]
        public var topSkills: [String]
        public var coreCompetencies: [String]
        
        public init(experiences: [DistilledExperience], topSkills: [String], coreCompetencies: [String]) {
            self.experiences = experiences
            self.topSkills = topSkills
            self.coreCompetencies = coreCompetencies
        }
    }

    public struct DistilledExperience: Codable, Hashable, Sendable {
        public var organization: String
        public var title: String
        public var timeframe: String
        public var highlights: [String] // Achievement bullets with metrics
        public var techUsed: [String]
        
        public init(organization: String, title: String, timeframe: String, highlights: [String], techUsed: [String]) {
            self.organization = organization
            self.title = title
            self.timeframe = timeframe
            self.highlights = highlights
            self.techUsed = techUsed
        }
    }

    public enum FileType: String, CaseIterable, Hashable, Codable, Identifiable, Sendable {
        case pdf
        case doc
        case txt

        public var id: Self { self }

        public var title: String {
            switch self {
            case .pdf:
                "PDF"
            case .doc:
                "DOC"
            case .txt:
                "TXT"
            }
        }

        public var fileExtension: String {
            rawValue
        }
    }

    public var id: UUID
    public var fileType: FileType
    public var originalFileName: String
    public var storedFileName: String
    public var importedAt: Date

    public init(
        id: UUID = UUID(),
        fileType: FileType,
        originalFileName: String,
        storedFileName: String,
        importedAt: Date = .now
    ) {
        self.id = id
        self.fileType = fileType
        self.originalFileName = originalFileName
        self.storedFileName = storedFileName
        self.importedAt = importedAt
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case fileType
        case originalFileName
        case storedFileName
        case importedAt
    }

    private enum LegacyCodingKeys: String, CodingKey {
        case title
        case updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let legacyContainer = try decoder.container(keyedBy: LegacyCodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        fileType = try container.decodeIfPresent(FileType.self, forKey: .fileType) ?? .txt
        let legacyTitle = try legacyContainer.decodeIfPresent(String.self, forKey: .title)
        originalFileName = try container.decodeIfPresent(String.self, forKey: .originalFileName) ?? legacyTitle ?? "Imported Resume"
        storedFileName = try container.decodeIfPresent(String.self, forKey: .storedFileName) ?? ""
        let legacyUpdatedAt = try legacyContainer.decodeIfPresent(Date.self, forKey: .updatedAt)
        importedAt = try container.decodeIfPresent(Date.self, forKey: .importedAt) ?? legacyUpdatedAt ?? .now
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(fileType, forKey: .fileType)
        try container.encode(originalFileName, forKey: .originalFileName)
        try container.encode(storedFileName, forKey: .storedFileName)
        try container.encode(importedAt, forKey: .importedAt)
    }
}
