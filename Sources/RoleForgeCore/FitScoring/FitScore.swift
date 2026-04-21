import Foundation

// Implements: V4B-F01, V4B-F03
public struct FitScore: Hashable, Sendable {
    public enum Confidence: String, Hashable, Sendable {
        case low
        case medium
        case high

        public var label: String {
            switch self {
            case .low: "Low confidence"
            case .medium: "Medium confidence"
            case .high: "High confidence"
            }
        }

        public var explanation: String {
            switch self {
            case .low:
                "Add bullets or keywords to your persona to improve accuracy."
            case .medium:
                "Score may improve with more persona bullets or keywords."
            case .high:
                "Based on your persona keywords and achievement bullets."
            }
        }
    }

    public var score: Double
    public var confidence: Confidence
    public var matchedKeywords: [String]
    public var partialKeywords: [String]
    public var unmatchedKeywords: [String]
    public var contributingBulletIDs: [UUID]

    public var scorePercent: Int { Int((score * 100).rounded()) }
    public var totalKeywords: Int { matchedKeywords.count + partialKeywords.count + unmatchedKeywords.count }
    public var isEmpty: Bool { totalKeywords == 0 }

    public init(
        score: Double,
        confidence: Confidence,
        matchedKeywords: [String],
        partialKeywords: [String],
        unmatchedKeywords: [String],
        contributingBulletIDs: [UUID]
    ) {
        self.score = score
        self.confidence = confidence
        self.matchedKeywords = matchedKeywords
        self.partialKeywords = partialKeywords
        self.unmatchedKeywords = unmatchedKeywords
        self.contributingBulletIDs = contributingBulletIDs
    }
}
