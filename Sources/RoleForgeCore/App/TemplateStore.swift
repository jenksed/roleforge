import Foundation
import Observation

@MainActor
@Observable
final class TemplateStore {
    var templates: [WorkflowTemplate] {
        didSet { onChange?() }
    }

    var onChange: (() -> Void)?

    init(templates: [WorkflowTemplate]) {
        self.templates = templates
    }

    func addNew(personaID: UUID?) -> UUID {
        let template = WorkflowTemplate(
            kind: .coverLetter,
            name: "New Template",
            summary: "Reusable workflow guidance",
            personaID: personaID,
            instructionText: ""
        )
        templates.insert(template, at: 0)
        return template.id
    }

    func duplicate(id: UUID) -> UUID? {
        guard let template = templates.first(where: { $0.id == id }) else { return nil }
        var copy = template
        copy.id = UUID()
        copy.name = "\(template.name) Copy"
        copy.updatedAt = .now
        templates.insert(copy, at: 0)
        return copy.id
    }

    func delete(id: UUID) {
        templates.removeAll { $0.id == id }
    }

    func templatesForApplication(personaID: UUID?) -> [WorkflowTemplate] {
        templates.filter { $0.personaID == nil || $0.personaID == personaID }
    }
}
