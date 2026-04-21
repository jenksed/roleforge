import Foundation

public struct OllamaAIClient: AIClient, Sendable {
    public let backend: ModelBackend = .ollamaLocal
    public let baseURL: URL
    public let profile: LocalModelProfile
    private let session: URLSession

    public init(
        baseURL: URL = URL(string: "http://127.0.0.1:11434")!,
        profile: LocalModelProfile = .qwen25_3bInstructQ4,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.profile = profile
        self.session = session
    }

    public func summarize(jobDescription: String) async throws -> String {
        try await generate(
            system: """
            You summarize job descriptions for a local career assistant. Return 4-6 concise bullet points focused on responsibilities, required skills, seniority, and signals that matter for tailoring an application.
            """,
            prompt: """
            Summarize this job description:

            \(jobDescription)
            """,
            temperature: 0.2,
            maxTokens: 320
        )
    }

    public func extractKeywords(from jobDescription: String) async throws -> [String] {
        let response = try await generate(
            system: """
            Extract ATS-style keywords from a job description. Return only a comma-separated list of up to 12 short keywords or phrases, no numbering and no commentary.
            """,
            prompt: jobDescription,
            temperature: 0.1,
            maxTokens: 120
        )

        return response
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    public func suggestPersonaFit(for jobDescription: String, personas: [Persona]) async throws -> PersonaFitSuggestion? {
        guard personas.isEmpty == false else { return nil }

        let personaList = personas.map {
            """
            ID: \($0.id.uuidString)
            Name: \($0.name)
            Headline: \($0.headline)
            Summary: \($0.summary)
            Keywords: \($0.keywords.joined(separator: ", "))
            """
        }.joined(separator: "\n\n")

        let response = try await generate(
            system: """
            Choose the best persona for a job description. Return exactly three lines:
            persona_id: <uuid>
            confidence: <0.0-1.0>
            explanation: <brief explanation>
            """,
            prompt: """
            Personas:
            \(personaList)

            Job description:
            \(jobDescription)
            """,
            temperature: 0.1,
            maxTokens: 180
        )

        return parsePersonaFit(response: response)
    }


    func generate(
        system: String,
        prompt: String,
        temperature: Double,
        maxTokens: Int
    ) async throws -> String {
        let requestBody = OllamaGenerateRequest(
            model: profile.ollamaModelName,
            prompt: profile.formatPrompt(system: system, user: prompt),
            stream: false,
            options: OllamaOptions(
                temperature: temperature,
                numCtx: profile.defaultContextWindow,
                numPredict: maxTokens
            )
        )
        
        #if DEBUG
        print("RoleForge AI -> Requesting prompt from \(profile.ollamaModelName)...")
        #endif

        var request = URLRequest(url: baseURL.appendingPathComponent("/api/generate"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            NSLog("RoleForge AI failed with status: %d", (response as? HTTPURLResponse)?.statusCode ?? 0)
            throw URLError(.badServerResponse)
        }

        let payload = try JSONDecoder().decode(OllamaGenerateResponse.self, from: data)
        let responseText = payload.response.trimmingCharacters(in: .whitespacesAndNewlines)
        
        #if DEBUG
        print("RoleForge AI <- Received response: \(responseText.prefix(100))...")
        #endif
        
        return responseText
    }

    private func parsePersonaFit(response: String) -> PersonaFitSuggestion? {
        let lines = response.split(whereSeparator: \.isNewline).map(String.init)
        let personaID = lines.first(where: { $0.lowercased().hasPrefix("persona_id:") })?
            .split(separator: ":", maxSplits: 1)
            .last
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let confidenceString = lines.first(where: { $0.lowercased().hasPrefix("confidence:") })?
            .split(separator: ":", maxSplits: 1)
            .last
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let explanation = lines.first(where: { $0.lowercased().hasPrefix("explanation:") })?
            .split(separator: ":", maxSplits: 1)
            .last
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

        guard let personaID, let uuid = UUID(uuidString: personaID) else { return nil }

        return PersonaFitSuggestion(
            personaID: uuid,
            confidence: Double(confidenceString ?? "") ?? 0,
            explanation: explanation ?? "Local model selected a persona."
        )
    }
}

struct ExtractedPersona: Codable {
    var name: String
    var headline: String
    var summary: String
    var keywords: [String]
    var targetIndustries: [String]
    var targetSeniority: String
}

extension OllamaAIClient {
    func distillPersona(text: String) async throws -> ExtractedPersona {
        let systemPrompt = "You are a professional resume analyst. Return ONLY raw JSON."
        let prompt = """
        Analyze this resume and extract the core professional identity.
        Return ONLY valid JSON matching this schema:
        {
          "name": "Full Name",
          "headline": "Professional Title (e.g. Senior Software Engineer)",
          "summary": "3-sentence executive summary",
          "keywords": ["Skill1", "Skill2"],
          "targetIndustries": ["Industry1"],
          "targetSeniority": "e.g. Senior, Lead, Director"
        }
        
        Resume Text:
        \(text)
        """
        
        let response = try await generate(
            system: systemPrompt,
            prompt: prompt,
            temperature: 0.1,
            maxTokens: 1000
        )
        
        let cleanedResponse = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let data = cleanedResponse.data(using: .utf8) else {
            throw NSError(domain: "OllamaAIClient", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to parse persona extraction"])
        }
        
        return try JSONDecoder().decode(ExtractedPersona.self, from: data)
    }
}

private struct OllamaGenerateRequest: Encodable {
    let model: String
    let prompt: String
    let stream: Bool
    let options: OllamaOptions
}

private struct OllamaOptions: Encodable {
    let temperature: Double
    let numCtx: Int
    let numPredict: Int

    enum CodingKeys: String, CodingKey {
        case temperature
        case numCtx = "num_ctx"
        case numPredict = "num_predict"
    }
}

private struct OllamaGenerateResponse: Decodable {
    let response: String
}
