import Testing
@testable import RoleForgeCore

// MARK: - Score computation

@Test func fitScoreWithEmptyJobKeywordsIsLowConfidenceZero() {
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["Swift", "iOS"], bullets: [
                              AchievementBullet(text: "Built iOS apps with Swift")
                          ])
    let result = FitScoringEngine.score(jobKeywords: [], persona: persona)
    #expect(result.score == 0)
    #expect(result.confidence == .low)
    #expect(result.isEmpty)
}

@Test func fitScoreWithNoPersonaEvidenceIsLowConfidenceZero() {
    let persona = Persona(name: "Engineer", headline: "", summary: "")
    let result = FitScoringEngine.score(jobKeywords: ["Swift", "iOS"], persona: persona)
    #expect(result.score == 0)
    #expect(result.confidence == .low)
    #expect(result.unmatchedKeywords == ["Swift", "iOS"])
}

@Test func fitScoreAllKeywordsMatchedScoresOne() {
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["Swift", "iOS", "Xcode", "SwiftUI", "architecture"])
    let result = FitScoringEngine.score(
        jobKeywords: ["Swift", "iOS", "SwiftUI"],
        persona: persona
    )
    #expect(result.score == 1.0)
    #expect(result.matchedKeywords.count == 3)
    #expect(result.partialKeywords.isEmpty)
    #expect(result.unmatchedKeywords.isEmpty)
}

@Test func fitScoreAllKeywordsUnmatchedScoresZero() {
    let persona = Persona(name: "Designer", headline: "", summary: "",
                          keywords: ["Figma", "typography", "color theory"])
    let result = FitScoringEngine.score(
        jobKeywords: ["Swift", "iOS", "Xcode"],
        persona: persona
    )
    #expect(result.score == 0.0)
    #expect(result.matchedKeywords.isEmpty)
    #expect(result.unmatchedKeywords.count == 3)
}

@Test func fitScorePartialMatchCountsAsHalfPoint() {
    // "machine learning" has two tokens: "machine" and "learning"
    // Persona only has "machine" → partial
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["machine"],
                          bullets: [AchievementBullet(text: "Built machine vision pipelines")])
    let result = FitScoringEngine.score(
        jobKeywords: ["machine learning"],
        persona: persona
    )
    #expect(result.partialKeywords == ["machine learning"])
    #expect(result.matchedKeywords.isEmpty)
    // score = 0.5 / 1 = 0.5
    #expect(result.score == 0.5)
}

@Test func fitScoreMixedMatchesComputeCorrectly() {
    // 2 matched, 2 unmatched → score = 2/4 = 0.5
    let persona = Persona(name: "PM", headline: "", summary: "",
                          keywords: ["strategy", "roadmap", "swift", "ios",
                                     "product", "leadership"])
    let result = FitScoringEngine.score(
        jobKeywords: ["strategy", "roadmap", "python", "java"],
        persona: persona
    )
    #expect(result.matchedKeywords.sorted() == ["roadmap", "strategy"])
    #expect(result.unmatchedKeywords.sorted() == ["java", "python"])
    #expect(result.score == 0.5)
}

@Test func fitScoreBulletContributionIsTracked() {
    let bullet = AchievementBullet(text: "Led iOS development with Swift and Xcode")
    let persona = Persona(name: "Engineer", headline: "", summary: "", bullets: [bullet])
    let result = FitScoringEngine.score(jobKeywords: ["Swift", "iOS"], persona: persona)
    #expect(result.contributingBulletIDs.contains(bullet.id))
}

@Test func fitScoreUnmatchedKeywordsProduceNoBulletContributions() {
    let bullet = AchievementBullet(text: "Designed Figma components")
    let persona = Persona(name: "Designer", headline: "", summary: "", bullets: [bullet])
    let result = FitScoringEngine.score(jobKeywords: ["Swift", "iOS"], persona: persona)
    #expect(result.contributingBulletIDs.isEmpty)
}

// MARK: - Confidence levels

@Test func fitScoreConfidenceIsLowWhenNoEvidence() {
    let result = FitScoringEngine.computeConfidence(bulletCount: 0, keywordCount: 0, jobKeywordCount: 3)
    #expect(result == .low)
}

@Test func fitScoreConfidenceIsLowWhenNoJobKeywords() {
    let result = FitScoringEngine.computeConfidence(bulletCount: 10, keywordCount: 10, jobKeywordCount: 0)
    #expect(result == .low)
}

@Test func fitScoreConfidenceIsMediumWithSparseEvidence() {
    let result = FitScoringEngine.computeConfidence(bulletCount: 2, keywordCount: 1, jobKeywordCount: 5)
    #expect(result == .medium)
}

@Test func fitScoreConfidenceIsHighWithRichEvidence() {
    let result = FitScoringEngine.computeConfidence(bulletCount: 4, keywordCount: 2, jobKeywordCount: 5)
    #expect(result == .high)
}

@Test func fitScoreConfidenceIsHighAtExactlyFiveEvidenceItems() {
    let result = FitScoringEngine.computeConfidence(bulletCount: 3, keywordCount: 2, jobKeywordCount: 5)
    #expect(result == .high)
}

// MARK: - Token normalization

@Test func fitScoreTokenNormalizationFiltersShortTokens() {
    let tokens = FitScoringEngine.normalizedTokens(from: "a an iOS")
    #expect(tokens.contains("ios"))
    #expect(!tokens.contains("a"))
    #expect(!tokens.contains("an"))
}

@Test func fitScoreTokenNormalizationIsLowercased() {
    let tokens = FitScoringEngine.normalizedTokens(from: "Swift SwiftUI")
    #expect(tokens.contains("swift"))
    #expect(tokens.contains("swiftui"))
}

// MARK: - GapReport

@Test func gapReportMatchedKeywordsHaveEvidenceRefs() {
    let bullet = AchievementBullet(text: "Led iOS development with Swift")
    let persona = Persona(name: "Engineer", headline: "", summary: "", bullets: [bullet])
    let report = FitScoringEngine.gapReport(jobKeywords: ["Swift", "iOS"], persona: persona)
    #expect(report.matched.count == 2)
    for match in report.matched {
        #expect(match.contributingBulletIDs.contains(bullet.id))
    }
}

@Test func gapReportUnmatchedKeywordsAppearAsGaps() {
    let persona = Persona(name: "Designer", headline: "", summary: "",
                          keywords: ["Figma", "typography"])
    let report = FitScoringEngine.gapReport(jobKeywords: ["Swift", "iOS"], persona: persona)
    #expect(report.gaps.count == 2)
    #expect(report.gaps.allSatisfy { !$0.isPartial })
    let gapKeywords = report.gaps.map(\.keyword)
    #expect(gapKeywords.contains("Swift"))
    #expect(gapKeywords.contains("iOS"))
}

@Test func gapReportGapItemsHaveAddBulletSuggestion() {
    let persona = Persona(name: "Designer", headline: "", summary: "")
    let report = FitScoringEngine.gapReport(jobKeywords: ["Python"], persona: persona)
    guard let gap = report.gaps.first else {
        Issue.record("Expected at least one gap")
        return
    }
    if case .addBullet(let prompt) = gap.suggestedAction {
        #expect(prompt.contains("Python"))
    } else {
        Issue.record("Expected addBullet suggestion")
    }
}

@Test func gapReportPartialMatchesAreInPartialBucketAndGaps() {
    // "machine learning" — "machine" found, "learning" not found → partial
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["machine"])
    let report = FitScoringEngine.gapReport(jobKeywords: ["machine learning"], persona: persona)
    #expect(report.partial.count == 1)
    #expect(report.partial.first?.keyword == "machine learning")
    // partial keywords also appear in gaps with isPartial=true
    let partialGaps = report.gaps.filter(\.isPartial)
    #expect(partialGaps.count == 1)
    #expect(partialGaps.first?.keyword == "machine learning")
}

@Test func gapReportEmptyWhenNoKeywords() {
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["Swift", "iOS"])
    let report = FitScoringEngine.gapReport(jobKeywords: [], persona: persona)
    #expect(report.isEmpty)
}

// MARK: - OpportunityQueueView sort logic

@Test func queueSortByFitScorePlacesHigherScoreFirst() {
    let personaA = Persona(name: "Engineer", headline: "", summary: "",
                           keywords: ["swift", "ios", "xcode", "swiftui", "architecture"])
    let personaB = Persona(name: "Designer", headline: "", summary: "",
                           keywords: ["figma"])

    let appA = ApplicationRecord(company: "A", title: "iOS Eng", status: .prospect,
                                  personaID: personaA.id,
                                  extractedKeywords: ["swift", "ios", "xcode", "swiftui", "architecture"])
    let appB = ApplicationRecord(company: "B", title: "UX Role", status: .prospect,
                                  personaID: personaB.id,
                                  extractedKeywords: ["swift", "ios", "python", "java", "rust"])

    let scoreA = FitScoringEngine.score(jobKeywords: appA.extractedKeywords, persona: personaA)
    let scoreB = FitScoringEngine.score(jobKeywords: appB.extractedKeywords, persona: personaB)

    #expect(scoreA.score > scoreB.score, "App A should score higher than App B")
}

@Test func queueApplicationWithNoKeywordsScoresZero() {
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["swift", "ios"])
    let app = ApplicationRecord(company: "Co", title: "Role", status: .prospect,
                                 personaID: persona.id,
                                 extractedKeywords: [])
    let score = FitScoringEngine.score(jobKeywords: app.extractedKeywords, persona: persona)
    #expect(score.score == 0)
    #expect(score.isEmpty)
}

@Test func fitScoreAndGapReportAreConsistentForSameInput() {
    let persona = Persona(name: "Engineer", headline: "", summary: "",
                          keywords: ["swift", "ios", "xcode", "swiftui", "architecture"])
    let keywords = ["swift", "python", "ios"]
    let score = FitScoringEngine.score(jobKeywords: keywords, persona: persona)
    let report = FitScoringEngine.gapReport(jobKeywords: keywords, persona: persona)
    // Score matched count should match report matched count
    #expect(score.matchedKeywords.count == report.matched.count)
    #expect(score.unmatchedKeywords.count == report.gaps.filter { !$0.isPartial }.count)
}

// MARK: - scorePercent helper

@Test func fitScorePercentRoundsCorrectly() {
    let score = FitScore(score: 0.666, confidence: .high,
                         matchedKeywords: [], partialKeywords: [],
                         unmatchedKeywords: [], contributingBulletIDs: [])
    #expect(score.scorePercent == 67)
}
