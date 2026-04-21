import Foundation

public struct TemplateDefaults: Hashable, Codable, Sendable {
    public var defaultPersonaID: UUID?
    public var coverLetterTone: String
    public var notes: String

    public init(
        defaultPersonaID: UUID? = nil,
        coverLetterTone: String = "",
        notes: String = ""
    ) {
        self.defaultPersonaID = defaultPersonaID
        self.coverLetterTone = coverLetterTone
        self.notes = notes
    }
}

public struct WorkflowTemplate: Identifiable, Hashable, Codable, Sendable {
    public enum Kind: String, CaseIterable, Identifiable, Codable, Sendable {
        case coverLetter
        case resumeTailoring
        case applicationPack

        public var id: Self { self }

        public var title: String {
            switch self {
            case .coverLetter:
                "Cover Letter"
            case .resumeTailoring:
                "Resume Tailoring"
            case .applicationPack:
                "Application Pack"
            }
        }
    }

    public var id: UUID
    public var kind: Kind
    public var name: String
    public var summary: String
    public var personaID: UUID?
    public var roleLane: String
    public var instructionText: String
    public var defaults: TemplateDefaults
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        kind: Kind,
        name: String,
        summary: String = "",
        personaID: UUID? = nil,
        roleLane: String = "",
        instructionText: String = "",
        defaults: TemplateDefaults = TemplateDefaults(),
        updatedAt: Date = .now
    ) {
        self.id = id
        self.kind = kind
        self.name = name
        self.summary = summary
        self.personaID = personaID
        self.roleLane = roleLane
        self.instructionText = instructionText
        self.defaults = defaults
        self.updatedAt = updatedAt
    }
}

public struct TemplateApplicationImpact: Hashable, Sendable {
    public var assignsDefaultPersona: Bool
    public var defaultPersonaID: UUID?
    public var appendsNotes: Bool
    public var notesPreview: String?
    public var preservesExistingNotes: Bool

    public init(
        assignsDefaultPersona: Bool,
        defaultPersonaID: UUID?,
        appendsNotes: Bool,
        notesPreview: String?,
        preservesExistingNotes: Bool
    ) {
        self.assignsDefaultPersona = assignsDefaultPersona
        self.defaultPersonaID = defaultPersonaID
        self.appendsNotes = appendsNotes
        self.notesPreview = notesPreview
        self.preservesExistingNotes = preservesExistingNotes
    }

    public var hasChanges: Bool {
        assignsDefaultPersona || appendsNotes
    }
}

public extension WorkflowTemplate {
    func impact(on application: ApplicationRecord) -> TemplateApplicationImpact {
        let noteSections = templateNoteSections
        let combinedNotes = noteSections.isEmpty ? nil : noteSections.joined(separator: "\n\n")
        let trimmedExistingNotes = application.notes.trimmedForWorkflow
        let assignsDefaultPersona = application.personaID == nil && defaults.defaultPersonaID != nil

        let appendsNotes: Bool
        if let combinedNotes {
            if trimmedExistingNotes.isEmpty {
                appendsNotes = true
            } else {
                appendsNotes = trimmedExistingNotes.contains(combinedNotes) == false
            }
        } else {
            appendsNotes = false
        }

        return TemplateApplicationImpact(
            assignsDefaultPersona: assignsDefaultPersona,
            defaultPersonaID: defaults.defaultPersonaID,
            appendsNotes: appendsNotes,
            notesPreview: combinedNotes,
            preservesExistingNotes: trimmedExistingNotes.isEmpty == false
        )
    }

    func applyingDefaults(to application: ApplicationRecord) -> ApplicationRecord {
        var updated = application
        let impact = impact(on: application)

        if impact.assignsDefaultPersona {
            updated.personaID = defaults.defaultPersonaID
        }

        if impact.appendsNotes, let notesPreview = impact.notesPreview {
            if updated.notes.trimmedForWorkflow.isEmpty {
                updated.notes = notesPreview
            } else {
                updated.notes += "\n\n\(notesPreview)"
            }
        }

        updated.updatedAt = .now
        return updated
    }

    private var templateNoteSections: [String] {
        [summary, defaults.notes]
            .map(\.trimmedForWorkflow)
            .filter { $0.isEmpty == false }
    }
}

private extension String {
    var trimmedForWorkflow: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
