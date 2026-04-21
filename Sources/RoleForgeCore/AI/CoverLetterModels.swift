import Foundation

public struct ResumeContext: Hashable, Sendable {
    public var fileType: ResumeVersion.FileType
    public var fileName: String
    public var extractedText: String?
    
    public init(fileType: ResumeVersion.FileType, fileName: String, extractedText: String?) {
        self.fileType = fileType
        self.fileName = fileName
        self.extractedText = extractedText
    }
}

public struct GroundedAchievementBullet: Hashable, Codable, Sendable {
    public var id: UUID
    public var referenceID: String // e.g. "Bullet #1"
    public var text: String

    public init(id: UUID, referenceID: String, text: String) {
        self.id = id
        self.referenceID = referenceID
        self.text = text
    }
}

public struct CoverLetterDraftRequest: Hashable, Sendable {
    public var company: String
    public var roleTitle: String
    public var jobDescription: String
    public var personaName: String
    public var personaHeadline: String
    public var personaSummary: String
    public var personaKeywords: [String]
    public var groundedAchievementBullets: [GroundedAchievementBullet]
    public var extractedKeywords: [String]
    public var personaValueProposition: String
    public var personaTonePreferences: String
    public var templateName: String?
    public var templateInstructions: String?
    public var templateTone: String?
    public var resumeContexts: [ResumeContext]

    public init(
        company: String,
        roleTitle: String,
        jobDescription: String,
        personaName: String,
        personaHeadline: String,
        personaSummary: String,
        personaKeywords: [String],
        groundedAchievementBullets: [GroundedAchievementBullet],
        extractedKeywords: [String],
        personaValueProposition: String = "",
        personaTonePreferences: String = "",
        templateName: String? = nil,
        templateInstructions: String? = nil,
        templateTone: String? = nil,
        resumeContexts: [ResumeContext]
    ) {
        self.company = company
        self.roleTitle = roleTitle
        self.jobDescription = jobDescription
        self.personaName = personaName
        self.personaHeadline = personaHeadline
        self.personaSummary = personaSummary
        self.personaKeywords = personaKeywords
        self.groundedAchievementBullets = groundedAchievementBullets
        self.extractedKeywords = extractedKeywords
        self.personaValueProposition = personaValueProposition
        self.personaTonePreferences = personaTonePreferences
        self.templateName = templateName
        self.templateInstructions = templateInstructions
        self.templateTone = templateTone
        self.resumeContexts = resumeContexts
    }
}

public struct CoverLetterDraft: Hashable, Codable, Sendable {
    public var body: String
    public var rationale: String
    public var citations: [String: UUID] // referenceID -> AchievementBullet.id

    public init(body: String, rationale: String, citations: [String: UUID] = [:]) {
        self.body = body
        self.rationale = rationale
        self.citations = citations
    }
}

public struct GroundedReview: Codable, Identifiable, Sendable {
    public var id: String { recommendation }

    public struct Gap: Codable, Sendable {
        public let requirement: String
        public let status: String // "Met", "Partial", "Missing"
        public let evidence: String?

        public init(requirement: String, status: String, evidence: String?) {
            self.requirement = requirement
            self.status = status
            self.evidence = evidence
        }
    }

    public let score: Int
    public let gaps: [Gap]
    public let recommendation: String

    public init(score: Int, gaps: [Gap], recommendation: String) {
        self.score = score
        self.gaps = gaps
        self.recommendation = recommendation
    }
}
