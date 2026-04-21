import Foundation

public enum AppSection: String, CaseIterable, Hashable, Identifiable {
    case dashboard
    case queue
    case personas
    case applications
    case assets
    case templates
    case analytics
    case settings

    public var id: Self { self }

    public var title: String {
        switch self {
        case .dashboard:
            "Dashboard"
        case .queue:
            "Opportunity Queue"
        case .personas:
            "Personas"
        case .applications:
            "Applications"
        case .assets:
            "Resume Library"
        case .templates:
            "Templates"
        case .analytics:
            "Analytics"
        case .settings:
            "Settings"
        }
    }

    public var systemImage: String {
        switch self {
        case .dashboard:
            "rectangle.3.group.bubble.left"
        case .queue:
            "list.bullet.rectangle.portrait"
        case .personas:
            "person.3.sequence"
        case .applications:
            "briefcase"
        case .assets:
            "doc.on.doc"
        case .templates:
            "doc.text"
        case .analytics:
            "chart.bar"
        case .settings:
            "gearshape"
        }
    }
}
