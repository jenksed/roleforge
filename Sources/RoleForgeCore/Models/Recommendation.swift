import Foundation

public struct Recommendation: Identifiable, Hashable {
    public enum Reason: Hashable {
        case highFitInactive(fitPercent: Int)
        case staleApplication(daysSinceActivity: Int)
        case pendingStep(description: String)

        public var title: String {
            switch self {
            case .highFitInactive: return "Strong fit — not yet applied"
            case .staleApplication: return "No recent activity"
            case .pendingStep(let desc): return desc
            }
        }

        public var systemImage: String {
            switch self {
            case .highFitInactive: return "star.circle.fill"
            case .staleApplication: return "clock.badge.exclamationmark"
            case .pendingStep: return "exclamationmark.circle"
            }
        }

        public var explanation: String {
            switch self {
            case .highFitInactive(let pct):
                return "This role is a \(pct)% fit for your persona but hasn't advanced past prospect or draft status."
            case .staleApplication(let days):
                return "No updates in \(days) days. Consider moving this forward or closing it."
            case .pendingStep(let desc):
                return desc
            }
        }
    }

    public let id: UUID
    public let applicationID: UUID
    public let applicationTitle: String
    public let applicationCompany: String
    public let reason: Reason
    public var isDismissed: Bool

    public init(applicationID: UUID, applicationTitle: String, applicationCompany: String, reason: Reason) {
        self.id = UUID()
        self.applicationID = applicationID
        self.applicationTitle = applicationTitle
        self.applicationCompany = applicationCompany
        self.reason = reason
        self.isDismissed = false
    }
}
