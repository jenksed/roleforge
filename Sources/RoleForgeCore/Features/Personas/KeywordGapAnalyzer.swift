import Foundation

enum KeywordGapAnalyzer {
    struct Report {
        let covered: [String]
        let missing: [String]
        var coveredCount: Int { covered.count }
        var missingCount: Int { missing.count }
    }

    static func analyze(keywords: [String], bullets: [AchievementBullet]) -> Report {
        let bulletCorpus = bullets.map { normalizedTokens(from: $0.text) }

        var covered = [String]()
        var missing = [String]()

        for keyword in keywords {
            let keyTokens = normalizedTokens(from: keyword)
            guard keyTokens.isEmpty == false else { continue }

            let isCovered = bulletCorpus.contains { bulletTokens in
                keyTokens.intersection(bulletTokens).isEmpty == false
            }

            if isCovered {
                covered.append(keyword)
            } else {
                missing.append(keyword)
            }
        }

        return Report(covered: covered, missing: missing)
    }

    static func normalizedTokens(from text: String) -> Set<String> {
        Set(
            text.localizedLowercase
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { $0.count > 2 }
        )
    }
}
