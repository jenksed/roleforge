import Foundation

// Implements: V4B-F03
public struct GapReport: Hashable, Sendable {

    public struct KeywordEvidence: Hashable, Sendable {
        public var keyword: String
        public var contributingBulletIDs: [UUID]
    }

    public struct GapItem: Hashable, Sendable {
        public enum SuggestedAction: Hashable, Sendable {
            case addBullet(prompt: String)
            case refineBullet(prompt: String)
        }
        public var keyword: String
        public var isPartial: Bool
        public var suggestedAction: SuggestedAction
    }

    public var matched: [KeywordEvidence]
    public var partial: [KeywordEvidence]
    public var gaps: [GapItem]

    public var isEmpty: Bool { matched.isEmpty && partial.isEmpty && gaps.isEmpty }

    public init(matched: [KeywordEvidence], partial: [KeywordEvidence], gaps: [GapItem]) {
        self.matched = matched
        self.partial = partial
        self.gaps = gaps
    }
}
