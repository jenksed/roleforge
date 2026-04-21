import SwiftUI

struct TemplatesView: View {
    let templates: [WorkflowTemplate]
    let personas: [Persona]
    @Binding var selectedTemplateID: WorkflowTemplate.ID?
    @Binding var searchText: String
    @Binding var kindFilter: WorkflowTemplate.Kind?
    let addTemplate: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            SectionExplanation(
                text: "Reusable drafting defaults tied to a persona lane. Apply a template to an application to set cover letter tone, notes, and positioning — without retyping it every time."
            )

            VStack(alignment: .leading, spacing: 12) {
                Picker("Type", selection: $kindFilter) {
                    Text("All Templates").tag(WorkflowTemplate.Kind?.none)
                    ForEach(WorkflowTemplate.Kind.allCases) { kind in
                        Text(kind.title).tag(Optional(kind))
                    }
                }
                .pickerStyle(.menu)

                HStack {
                    Button("New Template", systemImage: "plus") {
                        addTemplate()
                    }

                    Spacer()

                    Text("\(templates.count) shown")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            if templates.isEmpty {
                VStack(spacing: 16) {
                    ContentUnavailableView(
                        "No Templates",
                        systemImage: "doc.text",
                        description: Text("Templates store reusable cover letter tone, notes, and defaults so you apply consistent positioning across every application in a lane.")
                    )
                    Button("Create Template", action: addTemplate)
                }
                .frame(maxHeight: .infinity)
            } else {
                List(templates, selection: $selectedTemplateID) { template in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text(template.name)
                                .font(.headline)
                            TemplateKindChip(kind: template.kind)
                        }

                        Text(template.summary.isEmpty ? "No summary yet." : template.summary)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)

                        Text("\(personaName(for: template.personaID)) · \(template.roleLane.isEmpty ? "General" : template.roleLane)")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search templates")
    }

    private func personaName(for id: UUID?) -> String {
        guard let id, let persona = personas.first(where: { $0.id == id }) else {
            return "Unassigned"
        }

        return persona.name
    }
}

struct TemplateDetailView: View {
    @State private var isShowingDeleteConfirmation = false
    @Binding var template: WorkflowTemplate
    let personas: [Persona]
    let applicationCount: Int
    let navigateToApplications: () -> Void
    let duplicateTemplate: () -> Void
    let deleteTemplate: () -> Void

    var body: some View {
        Form {
            Section("Template") {
                if applicationCount > 0 {
                    Button {
                        navigateToApplications()
                    } label: {
                        Label(
                            "Applied to \(applicationCount) application\(applicationCount == 1 ? "" : "s")",
                            systemImage: "briefcase"
                        )
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.plain)
                }
                TextField("Name", text: nameBinding)
                Picker("Kind", selection: kindBinding) {
                    ForEach(WorkflowTemplate.Kind.allCases) { kind in
                        Text(kind.title).tag(kind)
                    }
                }
                Picker("Persona", selection: personaBinding) {
                    Text("Unassigned").tag(UUID?.none)
                    ForEach(personas) { persona in
                        Text(persona.name).tag(Optional(persona.id))
                    }
                }
                TextField("Role Lane", text: roleLaneBinding)
            }

            Section("Summary") {
                TextEditor(text: summaryBinding)
                    .frame(minHeight: 90)
            }

            Section("Instructions") {
                TextEditor(text: instructionBinding)
                    .frame(minHeight: 180)
            }

            Section("Defaults") {
                Picker("Default Persona", selection: defaultPersonaBinding) {
                    Text("None").tag(UUID?.none)
                    ForEach(personas) { persona in
                        Text(persona.name).tag(Optional(persona.id))
                    }
                }

                TextField("Cover Letter Tone", text: coverLetterToneBinding)

                TextEditor(text: defaultsNotesBinding)
                    .frame(minHeight: 100)
            }

            Section("Template Actions") {
                LabeledContent("Updated", value: template.updatedAt.formatted(date: .abbreviated, time: .shortened))

                Button("Duplicate Template", systemImage: "plus.square.on.square") {
                    duplicateTemplate()
                }

                Button("Delete Template", systemImage: "trash", role: .destructive) {
                    isShowingDeleteConfirmation = true
                }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog(
            "Delete this template?",
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Template", role: .destructive) {
                deleteTemplate()
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently removes the reusable template from RoleForge.")
        }
    }

    private var nameBinding: Binding<String> {
        Binding(
            get: { template.name },
            set: {
                template.name = $0
                template.updatedAt = .now
            }
        )
    }

    private var kindBinding: Binding<WorkflowTemplate.Kind> {
        Binding(
            get: { template.kind },
            set: {
                template.kind = $0
                template.updatedAt = .now
            }
        )
    }

    private var personaBinding: Binding<UUID?> {
        Binding(
            get: { template.personaID },
            set: {
                template.personaID = $0
                template.updatedAt = .now
            }
        )
    }

    private var roleLaneBinding: Binding<String> {
        Binding(
            get: { template.roleLane },
            set: {
                template.roleLane = $0
                template.updatedAt = .now
            }
        )
    }

    private var summaryBinding: Binding<String> {
        Binding(
            get: { template.summary },
            set: {
                template.summary = $0
                template.updatedAt = .now
            }
        )
    }

    private var instructionBinding: Binding<String> {
        Binding(
            get: { template.instructionText },
            set: {
                template.instructionText = $0
                template.updatedAt = .now
            }
        )
    }

    private var defaultPersonaBinding: Binding<UUID?> {
        Binding(
            get: { template.defaults.defaultPersonaID },
            set: {
                template.defaults.defaultPersonaID = $0
                template.updatedAt = .now
            }
        )
    }

    private var coverLetterToneBinding: Binding<String> {
        Binding(
            get: { template.defaults.coverLetterTone },
            set: {
                template.defaults.coverLetterTone = $0
                template.updatedAt = .now
            }
        )
    }

    private var defaultsNotesBinding: Binding<String> {
        Binding(
            get: { template.defaults.notes },
            set: {
                template.defaults.notes = $0
                template.updatedAt = .now
            }
        )
    }
}

private struct TemplateKindChip: View {
    let kind: WorkflowTemplate.Kind

    var body: some View {
        Text(kind.title)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.quaternary, in: Capsule())
    }
}
