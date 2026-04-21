import Foundation

struct HallucinationDetector {
    struct UnsupportedClaim: Identifiable {
        let id = UUID()
        let sentence: String
    }

    static func scan(body: String, citations: [String: UUID]) -> [UnsupportedClaim] {
        guard !body.isEmpty else { return [] }

        let achievementVerbs: Set<String> = [
            "led", "built", "delivered", "reduced", "increased", "improved",
            "achieved", "designed", "implemented", "managed", "launched",
            "grew", "saved", "generated", "created", "developed", "drove",
            "scaled", "secured", "negotiated", "spearheaded", "orchestrated"
        ]

        let sentences = body
            .components(separatedBy: CharacterSet(charactersIn: ".!?\n"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count > 25 }

        return sentences.compactMap { sentence -> UnsupportedClaim? in
            guard !sentence.contains("[Bullet #") else { return nil }

            let hasMetric = sentence.range(of: #"\b\d+[\.,]?\d*\s*[%x]?\b|\$\d+"#, options: .regularExpression) != nil
            let words = Set(sentence.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty })
            let hasAchievementVerb = !achievementVerbs.isDisjoint(with: words)

            guard hasMetric || hasAchievementVerb else { return nil }
            return UnsupportedClaim(sentence: sentence)
        }
    }
}
