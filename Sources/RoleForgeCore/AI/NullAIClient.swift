import Foundation

struct NullAIClient: AIClient, Sendable {
    let backend: ModelBackend = .disabled

    func summarize(jobDescription: String) async throws -> String {
        let trimmed = jobDescription
            .split(whereSeparator: \.isNewline)
            .map(String.init)
            .first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty })

        return trimmed ?? "AI is disabled. Add a local backend to enable summaries."
    }

    func extractKeywords(from jobDescription: String) async throws -> [String] {
        let stopWords = Set([
            "and", "the", "for", "with", "that", "this", "from", "have", "your",
            "will", "into", "role", "team", "work", "years", "you", "our"
        ])

        let tokens = jobDescription
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 3 && !stopWords.contains($0) }

        return Array(Set(tokens)).sorted().prefix(8).map(\.self)
    }

    func suggestPersonaFit(for jobDescription: String, personas: [Persona]) async throws -> PersonaFitSuggestion? {
        let keywords = Set(try await extractKeywords(from: jobDescription))

        let scored = personas.compactMap { persona -> PersonaFitSuggestion? in
            let personaKeywords = Set(persona.keywords.map { $0.lowercased() })
            let matches = keywords.intersection(personaKeywords)
            guard !matches.isEmpty else { return nil }

            let confidence = min(1.0, Double(matches.count) / Double(max(persona.keywords.count, 1)))
            return PersonaFitSuggestion(
                personaID: persona.id,
                confidence: confidence,
                explanation: "Matched keywords: \(matches.sorted().joined(separator: ", "))"
            )
        }

        return scored.max(by: { $0.confidence < $1.confidence })
    }

    func performGroundedReview(jobDescription: String, structuredProfile: ResumeVersion.StructuredProfile) async throws -> GroundedReview? {
        nil
    }

    func suggestHonestAlignment(roleTitle: String, resumeText: String) async throws -> String? {
        nil
    }

    func draftCoverLetter(for request: CoverLetterDraftRequest) async throws -> CoverLetterDraft {
        let topGroundedBullets = request.groundedAchievementBullets.prefix(2)
        var citations: [String: UUID] = [:]
        
        for bullet in topGroundedBullets {
            citations[bullet.referenceID] = bullet.id
        }

        let resumeSignal = request.resumeContexts.first(where: {
            guard let extractedText = $0.extractedText else { return false }
            return extractedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        })?.extractedText?
            .split(whereSeparator: \.isNewline)
            .map(String.init)
            .first(where: { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false })

        let keywordsLine = request.extractedKeywords.prefix(5).joined(separator: ", ")
        let bulletSection = topGroundedBullets.isEmpty
            ? ""
            : topGroundedBullets.map { "- \($0.text) [\($0.referenceID)]" }.joined(separator: "\n")
        let templateLead = [request.templateName, request.templateTone]
            .compactMap { value in
                guard let value, value.isEmpty == false else { return nil }
                return value
            }
            .joined(separator: " · ")

        let body = """
        Dear Hiring Team,

        I am applying for the \(request.roleTitle) role at \(request.company). My background as \(request.personaName.lowercased()) aligns well with the needs described in the role, especially around \(keywordsLine.isEmpty ? "cross-functional execution and communication" : keywordsLine).\(templateLead.isEmpty ? "" : " I am shaping this draft using the \(templateLead) template guidance.")

        \(request.personaSummary)

        \(resumeSignal ?? "My resume materials show experience turning ambiguous priorities into measurable outcomes.")

        \(bulletSection.isEmpty ? "" : "A few relevant examples:\n\(bulletSection)\n")

        I would welcome the opportunity to contribute that experience to \(request.company) and would be glad to discuss how my background fits your team.

        Sincerely,
        \(request.personaName)
        """

        let rationale = """
        Generated with the disabled placeholder backend. Inputs included persona summary, achievement bullets with citations, job-description keywords, template guidance, and any extracted TXT resume content.
        """

        return CoverLetterDraft(body: body, rationale: rationale, citations: citations)
    }
}
