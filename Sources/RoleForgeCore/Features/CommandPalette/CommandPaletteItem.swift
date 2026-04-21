import Foundation

struct CommandPaletteItem: Identifiable {
    enum Kind {
        case navigation, application, persona, action

        var label: String {
            switch self {
            case .navigation: return "Navigate"
            case .application: return "Applications"
            case .persona: return "Personas"
            case .action: return "Actions"
            }
        }

        var order: Int {
            switch self {
            case .action: return 0
            case .navigation: return 1
            case .application: return 2
            case .persona: return 3
            }
        }
    }

    let id: UUID
    let label: String
    let subtitle: String?
    let systemImage: String
    let kind: Kind
    let action: () -> Void

    init(label: String, subtitle: String? = nil, systemImage: String, kind: Kind = .action, action: @escaping () -> Void) {
        self.id = UUID()
        self.label = label
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.kind = kind
        self.action = action
    }
}
