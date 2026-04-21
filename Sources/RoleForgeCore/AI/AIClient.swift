import Foundation

public protocol AIClient: Sendable {
    var backend: ModelBackend { get }
    func summarize(jobDescription: String) async throws -> String
    func extractKeywords(from jobDescription: String) async throws -> [String]
    func suggestPersonaFit(for jobDescription: String, personas: [Persona]) async throws -> PersonaFitSuggestion?
    func draftCoverLetter(for request: CoverLetterDraftRequest) async throws -> CoverLetterDraft
    func performGroundedReview(jobDescription: String, structuredProfile: ResumeVersion.StructuredProfile) async throws -> GroundedReview?
    func suggestHonestAlignment(roleTitle: String, resumeText: String) async throws -> String?
}

public enum ModelBackend: String, CaseIterable, Identifiable, Sendable {
    case disabled
    case ollamaLocal
    case llamaCppLocal

    public var id: Self { self }

    public var title: String {
        switch self {
        case .disabled:
            "Disabled"
        case .ollamaLocal:
            "Ollama Local"
        case .llamaCppLocal:
            "llama.cpp Local"
        }
    }

    public var availabilityLabel: String {
        switch self {
        case .disabled:
            "Unavailable"
        case .ollamaLocal, .llamaCppLocal:
            "Available"
        }
    }

    public var limitationsSummary: String {
        switch self {
        case .disabled:
            "RoleForge can still track personas, applications, templates, notes, exports, and attachments, but AI drafting and grounded review will be limited."
        case .ollamaLocal:
            "Local AI workflows are enabled. Performance and output quality depend on the installed model and whether the local Ollama runtime is reachable."
        case .llamaCppLocal:
            "llama.cpp support is recognized in the product model, but this repo does not yet expose a runnable llama.cpp client path."
        }
    }
}

public struct PersonaFitSuggestion: Hashable, Sendable {
    public var personaID: UUID
    public var confidence: Double
    public var explanation: String
    
    public init(personaID: UUID, confidence: Double, explanation: String) {
        self.personaID = personaID
        self.confidence = confidence
        self.explanation = explanation
    }
}
