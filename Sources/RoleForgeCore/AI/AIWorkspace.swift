import Foundation

@MainActor
@Observable
public final class AIWorkspace {
    public enum KeywordExtractionResult: Equatable, Sendable {
        case success([String])
        case failure(String)
    }

    public enum OllamaStatus: Equatable {
        case unknown
        case running
        case unreachable
        case starting
    }

    public var backend: ModelBackend
    public var activeProfile: LocalModelProfile?
    public var ollamaStatus: OllamaStatus = .unknown
    private let client: AIClient
    private var ollamaProcess: Process?

    public init(client: AIClient? = nil) {
        let resolvedClient = client ?? AIWorkspace.makeDefaultClient()
        self.client = resolvedClient
        self.backend = resolvedClient.backend
        if let ollamaClient = resolvedClient as? OllamaAIClient {
            self.activeProfile = ollamaClient.profile
        } else {
            self.activeProfile = nil
        }
    }

    public var backendStatusSummary: String {
        switch backend {
        case .disabled:
            return "Local AI is currently disabled."
        case .ollamaLocal:
            switch ollamaStatus {
            case .running:
                if let activeProfile {
                    return "Ollama is running with \(activeProfile.displayName)."
                }
                return "Ollama is running."
            case .unreachable:
                return "Ollama is not reachable at http://127.0.0.1:11434. Start it with the button below."
            case .starting:
                return "Starting Ollama..."
            case .unknown:
                if let activeProfile {
                    return "Using \(activeProfile.displayName) through Ollama."
                }
                return "Using Ollama Local."
            }
        case .llamaCppLocal:
            return "Configured for llama.cpp Local, but no runtime client is active in this build."
        }
    }

    public var activeProfileDisplayName: String {
        activeProfile?.displayName ?? "None"
    }

    public func checkOllamaHealth() async {
        guard backend == .ollamaLocal else { return }
        let url = URL(string: "http://127.0.0.1:11434")!
        do {
            let (_, response) = try await URLSession.shared.data(from: url)
            ollamaStatus = (response as? HTTPURLResponse)?.statusCode == 200 ? .running : .unreachable
        } catch {
            ollamaStatus = .unreachable
        }
    }

    public func startOllamaIfNeeded() async {
        await checkOllamaHealth()
        guard ollamaStatus == .unreachable else { return }
        await startOllama()
    }

    public func startOllama() async {
        guard let ollamaPath = Self.findOllamaBinary() else {
            ollamaStatus = .unreachable
            return
        }
        ollamaStatus = .starting
        let process = Process()
        process.executableURL = URL(fileURLWithPath: ollamaPath)
        process.arguments = ["serve"]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            ollamaProcess = process
        } catch {
            ollamaStatus = .unreachable
            return
        }
        // Poll until reachable (up to 8 seconds)
        for _ in 0..<8 {
            try? await Task.sleep(for: .seconds(1))
            await checkOllamaHealth()
            if ollamaStatus == .running { return }
        }
        if ollamaStatus != .running { ollamaStatus = .unreachable }
    }

    private static func findOllamaBinary() -> String? {
        let candidates = [
            "/opt/homebrew/bin/ollama",
            "/usr/local/bin/ollama",
            "/usr/bin/ollama"
        ]
        return candidates.first { FileManager.default.fileExists(atPath: $0) }
    }

    public func extractKeywords(from jobDescription: String) async -> [String] {
        let trimmed = jobDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        do {
            return try await client.extractKeywords(from: trimmed)
        } catch {
            return []
        }
    }

    public func extractKeywordsWithFeedback(from jobDescription: String) async -> KeywordExtractionResult {
        let trimmed = jobDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else {
            return .failure("Add a job description before running keyword extraction.")
        }

        guard backend != .disabled else {
            return .failure("Keyword extraction requires an active local AI backend. Enable Ollama Local to continue.")
        }

        do {
            let keywords = try await client.extractKeywords(from: trimmed)
            guard keywords.isEmpty == false else {
                return .failure("No keywords were extracted. Verify the job description has enough detail and that the local model is responding.")
            }

            return .success(keywords)
        } catch {
            return .failure("Keyword extraction failed with the current backend. Verify the local model runtime is available and try again.")
        }
    }

    public func draftCoverLetter(
        for application: ApplicationRecord,
        persona: Persona,
        template: WorkflowTemplate? = nil
    ) async -> CoverLetterDraft? {
        let trimmedJobDescription = application.jobDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedJobDescription.isEmpty == false else { return nil }

        let resumeContexts = persona.resumeVersions.map { resumeVersion in
            ResumeContext(
                fileType: resumeVersion.fileType,
                fileName: resumeVersion.originalFileName,
                extractedText: AppPersistence.extractedResumeText(for: resumeVersion, personaID: persona.id)
            )
        }

        let groundedBullets = persona.bullets.enumerated().map { index, bullet in
            GroundedAchievementBullet(
                id: bullet.id,
                referenceID: "Bullet #\(index + 1)",
                text: bullet.text
            )
        }

        let request = CoverLetterDraftRequest(
            company: application.company,
            roleTitle: application.title,
            jobDescription: trimmedJobDescription,
            personaName: persona.name,
            personaHeadline: persona.headline,
            personaSummary: persona.summary,
            personaKeywords: persona.keywords,
            groundedAchievementBullets: groundedBullets,
            extractedKeywords: application.extractedKeywords,
            personaValueProposition: persona.valueProposition,
            personaTonePreferences: persona.tonePreferences,
            templateName: template?.name,
            templateInstructions: template?.instructionText,
            templateTone: template?.defaults.coverLetterTone,
            resumeContexts: resumeContexts
        )

        do {
            return try await client.draftCoverLetter(for: request)
        } catch {
            return nil
        }
    }

    public func suggestHonestAlignment(
        for application: ApplicationRecord,
        persona: Persona
    ) async -> String? {
        let resumeText = persona.resumeVersions
            .compactMap { AppPersistence.extractedResumeText(for: $0, personaID: persona.id) }
            .joined(separator: "\n\n")
        guard !resumeText.isEmpty else { return nil }
        return try? await client.suggestHonestAlignment(roleTitle: application.title, resumeText: resumeText)
    }

    public struct BulletMatch: Identifiable, Hashable, Sendable {
        public let bullet: AchievementBullet
        public let score: Double

        public var id: UUID { bullet.id }

        public init(bullet: AchievementBullet, score: Double) {
            self.bullet = bullet
            self.score = score
        }

        public var scoreLabel: String {
            "\(Int((score * 100).rounded()))%"
        }
    }

    public func semanticBulletMatches(
        for query: String,
        persona: Persona,
        limit: Int = 5
    ) async -> [BulletMatch] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedQuery.isEmpty == false else { return [] }
        guard persona.bullets.isEmpty == false else { return [] }

        if let queryVector = await VectorClient.shared.generateEmbedding(for: trimmedQuery) {
            let scored = await scoreBullets(using: queryVector, persona: persona)
            if scored.isEmpty == false {
                return Array(scored.prefix(limit))
            }
        }

        let fallback = persona.bullets
            .map { bullet in
                BulletMatch(
                    bullet: bullet,
                    score: lexicalOverlapScore(query: trimmedQuery, candidate: bullet.text)
                )
            }
            .filter { $0.score > 0 }
            .sorted { lhs, rhs in
                if lhs.score == rhs.score {
                    return lhs.bullet.text < rhs.bullet.text
                }
                return lhs.score > rhs.score
            }

        return Array(fallback.prefix(limit))
    }

    public func performGroundedReview(
        for application: ApplicationRecord,
        resume: ResumeVersion,
        persona: Persona
    ) async -> GroundedReview? {
        guard let profile = AppPersistence.loadStructuredProfile(for: resume, personaID: persona.id) else { return nil }
        return try? await client.performGroundedReview(
            jobDescription: application.jobDescription,
            structuredProfile: profile
        )
    }

    private static func makeDefaultClient() -> AIClient {
        if ProcessInfo.processInfo.environment["ROLEFORGE_DISABLE_AI"] == "1" {
            return NullAIClient()
        }

        if let model = ProcessInfo.processInfo.environment["ROLEFORGE_OLLAMA_MODEL"],
           let profile = LocalModelProfile.allCases.first(where: { $0.ollamaModelName == model || $0.rawValue == model }) {
            return OllamaAIClient(profile: profile)
        }

        return OllamaAIClient()
    }

    private func scoreBullets(using queryVector: [Double], persona: Persona) async -> [BulletMatch] {
        var matches = [BulletMatch]()

        for bullet in persona.bullets {
            guard let bulletVector = await VectorClient.shared.generateEmbedding(for: bullet.text) else {
                continue
            }

            let similarity = await VectorClient.shared.similarity(queryVector, bulletVector)
            matches.append(BulletMatch(bullet: bullet, score: similarity))
        }

        return matches.sorted { lhs, rhs in
            if lhs.score == rhs.score {
                return lhs.bullet.text < rhs.bullet.text
            }
            return lhs.score > rhs.score
        }
    }

    private func lexicalOverlapScore(query: String, candidate: String) -> Double {
        let queryTokens = Self.normalizedTokens(from: query)
        let candidateTokens = Self.normalizedTokens(from: candidate)

        guard queryTokens.isEmpty == false, candidateTokens.isEmpty == false else { return 0 }

        let overlap = queryTokens.intersection(candidateTokens)
        return Double(overlap.count) / Double(queryTokens.count)
    }

    private static func normalizedTokens(from text: String) -> Set<String> {
        Set(
            text.localizedLowercase
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { $0.count > 2 }
        )
    }
}
