import SwiftUI

struct TemplateSelectorSection: View {
    @Binding var application: ApplicationRecord
    let templates: [WorkflowTemplate]
    let personas: [Persona]
    let onApplyTemplate: (WorkflowTemplate) -> Void

    private var selectedTemplate: WorkflowTemplate? {
        guard let id = application.appliedTemplateID else { return nil }
        return templates.first(where: { $0.id == id })
    }

    var body: some View {
        Section("Template") {
            if templates.isEmpty {
                Text("No templates available yet.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Applied Template", selection: $application.appliedTemplateID) {
                    Text("None").tag(UUID?.none)
                    ForEach(templates) { template in
                        Text(template.name).tag(Optional(template.id))
                    }
                }

                if let template = selectedTemplate {
                    let impact = template.impact(on: application)

                    VStack(alignment: .leading, spacing: 8) {
                        if let templatePersonaID = template.personaID {
                            let name = personas.first(where: { $0.id == templatePersonaID })?.name ?? "Unknown"
                            if templatePersonaID != application.personaID {
                                Label("This template is designed for \(name), not the currently assigned persona.", systemImage: "exclamationmark.triangle")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            } else {
                                Label("Designed for \(name)", systemImage: "person.crop.circle")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Text(template.summary.isEmpty ? "No summary yet." : template.summary)
                            .foregroundStyle(.secondary)

                        if template.defaults.coverLetterTone.isEmpty == false {
                            Text("Tone: \(template.defaults.coverLetterTone)")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }

                        TemplateImpactSummary(
                            impact: impact,
                            defaultPersonaName: personas.first(where: { $0.id == impact.defaultPersonaID })?.name
                        )

                        HStack {
                            Button(impact.hasChanges ? "Apply Template Guidance" : "Template Already Applied") {
                                onApplyTemplate(template)
                            }
                            .buttonStyle(.bordered)
                            .disabled(impact.hasChanges == false)

                            Spacer()

                            Text(template.kind.title)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.quaternary, in: Capsule())
                        }
                    }
                } else {
                    Text("Choose a template to apply reusable drafting guidance.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
