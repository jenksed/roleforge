import Foundation

extension OllamaAIClient {
    public func draftCoverLetter(for request: CoverLetterDraftRequest) async throws -> CoverLetterDraft {
        let resumeText = request.resumeContexts
            .compactMap { context -> String? in
                guard let text = context.extractedText else { return nil }
                return "[\(context.fileType.title) \(context.fileName)]\n\(text)"
            }
            .joined(separator: "\n\n")

        let bullets = request.groundedAchievementBullets
            .prefix(6)
            .map { "[\($0.referenceID)]: \($0.text)" }
            .joined(separator: "\n")

        let templateSection = """
        Template:
        Name: \(request.templateName ?? "None")
        Tone: \(request.templateTone ?? "Default")
        Instructions: \(request.templateInstructions?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? request.templateInstructions! : "None")
        """

        var positioning = ""
        if request.personaValueProposition.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            positioning += "\nValue Proposition: \(request.personaValueProposition)"
        }
        if request.personaTonePreferences.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            positioning += "\nTone & Emphasis: \(request.personaTonePreferences)"
        }
        let positioningSection = positioning.isEmpty ? "" : "\nPersona Positioning (anchor your framing to these):\(positioning)\n"

        let response = try await generate(
            system: """
            You draft concise, truthful, job-targeted cover letters. Use ONLY the supplied evidence. Do not invent achievements, employers, education, or metrics.\(positioningSection)
            Grounding Rules:
            1. Every achievement or metric you include must be followed by its citation in brackets, e.g. [Bullet #1].
            2. If you include information from the resume text, cite the source file if possible.

            Output Format:
            You MUST return ONLY valid JSON in this format:
            {
              "body": "The full cover letter text with [Bullet #X] citations",
              "rationale": "Brief explanation of why you chose specific evidence for this role"
            }
            """,
            prompt: """
            Company: \(request.company)
            Role: \(request.roleTitle)

            Persona:
            Name: \(request.personaName)
            Headline: \(request.personaHeadline)
            Summary: \(request.personaSummary)
            Keywords: \(request.personaKeywords.joined(separator: ", "))

            Achievement bullets (available for citation):
            \(bullets)

            Job description:
            \(request.jobDescription)

            Extracted keywords:
            \(request.extractedKeywords.joined(separator: ", "))

            \(templateSection)

            Resume evidence:
            \(resumeText.isEmpty ? "No extracted resume text available." : resumeText)

            Return the JSON-wrapped draft now.
            """,
            temperature: 0.3,
            maxTokens: profile.defaultMaxOutputTokens
        )

        let cleaned = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        struct DraftJSON: Decodable { let body: String; let rationale: String }
        let draft = try JSONDecoder().decode(DraftJSON.self, from: Data(cleaned.utf8))

        var citations: [String: UUID] = [:]
        for bullet in request.groundedAchievementBullets where draft.body.contains("[\(bullet.referenceID)]") {
            citations[bullet.referenceID] = bullet.id
        }

        return CoverLetterDraft(body: draft.body, rationale: draft.rationale, citations: citations)
    }

    public func performGroundedReview(
        jobDescription: String,
        structuredProfile: ResumeVersion.StructuredProfile
    ) async throws -> GroundedReview? {
        guard let profileData = try? JSONEncoder().encode(structuredProfile),
              let profileJSON = String(data: profileData, encoding: .utf8) else { return nil }

        let response = try await generate(
            system: "You are a factual career analyst. Match the Job Description against the Structured Profile. Do not hallucinate.",
            prompt: """
            Job Description:
            \(jobDescription)

            Structured Resume Profile:
            \(profileJSON)

            Task: Provide a factual gap analysis.
            Rules:
            1. Only list evidence if it exists in the Structured Profile.
            2. If a JD requirement is not found, mark as "Missing".
            3. Return ONLY valid JSON:
            {
              "score": 0-100,
              "gaps": [{ "requirement": "Skill/Need", "status": "Met/Partial/Missing", "evidence": "Specific quote or 'None'" }],
              "recommendation": "Short strategic advice"
            }
            """,
            temperature: 0.1,
            maxTokens: 1500
        )

        let cleaned = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleaned.data(using: .utf8) else { return nil }
        return try JSONDecoder().decode(GroundedReview.self, from: data)
    }

    public func suggestHonestAlignment(roleTitle: String, resumeText: String) async throws -> String? {
        let prompt = LocalModelProfile.alignmentPrompt(for: roleTitle)
        return try await generate(
            system: "You are a career strategist specializing in technical alignment.",
            prompt: "\(prompt)\n\nCandidate Resume Data:\n\(resumeText)",
            temperature: 0.1,
            maxTokens: 1000
        )
    }

    func distillResume(text: String) async throws -> ResumeVersion.StructuredProfile {
        let response = try await generate(
            system: "You are a technical career data extractor. Return ONLY raw JSON.",
            prompt: """
            Convert the following raw resume text into a structured JSON profile.

            Rules:
            1. Extract experience as a list of organizations.
            2. Capture specific metrics and achievements in 'highlights'.
            3. Identify technical tools and languages in 'techUsed'.
            4. Return ONLY valid JSON matching this schema:
            {
              "experiences": [{ "organization": "", "title": "", "timeframe": "", "highlights": [""], "techUsed": [""] }],
              "topSkills": [""],
              "coreCompetencies": [""]
            }

            Resume Text:
            \(text)
            """,
            temperature: 0.1,
            maxTokens: 1500
        )

        let cleaned = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleaned.data(using: .utf8) else {
            throw NSError(domain: "OllamaAIClient", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to parse LLM response as UTF-8"])
        }

        return try JSONDecoder().decode(ResumeVersion.StructuredProfile.self, from: data)
    }
}
