import Foundation

// Local, synchronous, deterministic — no AI client or network required.
public enum FitScoringEngine {

    // MARK: - Public API

    public static func score(jobKeywords: [String], persona: Persona) -> FitScore {
        let result = analyze(jobKeywords: jobKeywords, persona: persona)
        return result.toFitScore()
    }

    public static func gapReport(jobKeywords: [String], persona: Persona) -> GapReport {
        let result = analyze(jobKeywords: jobKeywords, persona: persona)
        return result.toGapReport()
    }

    // MARK: - Internal analysis

    struct EngineResult {
        struct KeywordResult {
            var keyword: String
            var contributingBulletIDs: [UUID]
        }
        var matched: [KeywordResult]
        var partial: [KeywordResult]
        var unmatched: [String]
        var confidence: FitScore.Confidence

        func toFitScore() -> FitScore {
            let total = Double(matched.count + partial.count + unmatched.count)
            let score = total > 0
                ? (Double(matched.count) + Double(partial.count) * 0.5) / total
                : 0.0
            let allBulletIDs = (matched + partial).flatMap(\.contributingBulletIDs)
            return FitScore(
                score: score,
                confidence: confidence,
                matchedKeywords: matched.map(\.keyword),
                partialKeywords: partial.map(\.keyword),
                unmatchedKeywords: unmatched,
                contributingBulletIDs: Array(Set(allBulletIDs))
            )
        }

        func toGapReport() -> GapReport {
            let matchedEvidence = matched.map { GapReport.KeywordEvidence(keyword: $0.keyword, contributingBulletIDs: $0.contributingBulletIDs) }
            let partialEvidence = partial.map { GapReport.KeywordEvidence(keyword: $0.keyword, contributingBulletIDs: $0.contributingBulletIDs) }
            let gaps = unmatched.map { keyword in
                GapReport.GapItem(
                    keyword: keyword,
                    isPartial: false,
                    suggestedAction: .addBullet(prompt: "Add a bullet about your experience with \(keyword)")
                )
            } + partial.map { kw in
                GapReport.GapItem(
                    keyword: kw.keyword,
                    isPartial: true,
                    suggestedAction: .refineBullet(prompt: "Add more detail about \(kw.keyword) to strengthen this partial match")
                )
            }
            return GapReport(matched: matchedEvidence, partial: partialEvidence, gaps: gaps)
        }
    }

    static func analyze(jobKeywords: [String], persona: Persona) -> EngineResult {
        let confidence = computeConfidence(
            bulletCount: persona.bullets.count,
            keywordCount: persona.keywords.count,
            jobKeywordCount: jobKeywords.count
        )

        guard !jobKeywords.isEmpty else {
            return EngineResult(matched: [], partial: [], unmatched: [], confidence: confidence)
        }

        let personaEvidenceTokens = buildPersonaTokens(persona: persona)
        let bulletTokenMap = persona.bullets.map { (id: $0.id, tokens: normalizedTokens(from: $0.text)) }

        var matched: [EngineResult.KeywordResult] = []
        var partial: [EngineResult.KeywordResult] = []
        var unmatched: [String] = []

        for keyword in jobKeywords {
            let keyTokens = normalizedTokens(from: keyword)
            guard !keyTokens.isEmpty else { continue }

            let matchedTokenCount = keyTokens.intersection(personaEvidenceTokens).count
            let bulletIDs = bulletTokenMap
                .filter { !keyTokens.intersection($0.tokens).isEmpty }
                .map(\.id)

            if matchedTokenCount == keyTokens.count {
                matched.append(EngineResult.KeywordResult(keyword: keyword, contributingBulletIDs: bulletIDs))
            } else if matchedTokenCount > 0 {
                partial.append(EngineResult.KeywordResult(keyword: keyword, contributingBulletIDs: bulletIDs))
            } else {
                unmatched.append(keyword)
            }
        }

        return EngineResult(matched: matched, partial: partial, unmatched: unmatched, confidence: confidence)
    }

    // MARK: - Helpers

    static func computeConfidence(bulletCount: Int, keywordCount: Int, jobKeywordCount: Int) -> FitScore.Confidence {
        guard jobKeywordCount > 0 else { return .low }
        let evidenceCount = bulletCount + keywordCount
        guard evidenceCount > 0 else { return .low }
        return evidenceCount >= 5 ? .high : .medium
    }

    static func normalizedTokens(from text: String) -> Set<String> {
        Set(
            text.localizedLowercase
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { $0.count > 2 }
        )
    }

    private static func buildPersonaTokens(persona: Persona) -> Set<String> {
        var tokens = normalizedTokens(from: persona.keywords.joined(separator: " "))
        for bullet in persona.bullets {
            tokens.formUnion(normalizedTokens(from: bullet.text))
        }
        return tokens
    }
}
