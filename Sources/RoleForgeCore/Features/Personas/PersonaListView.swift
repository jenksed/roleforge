import SwiftUI

struct PersonaListView: View {
    let personas: [Persona]
    let addPersona: () -> Void
    @Binding var selectedPersonaID: Persona.ID?
    @Binding var searchText: String
    @Binding var showArchived: Bool

    var body: some View {
        VStack(spacing: 0) {
            SectionExplanation(
                text: "Personas are the professional lanes you apply under. Each application, cover letter, and AI draft is grounded to one persona's bullets, keywords, and resume."
            )

            HStack(spacing: 10) {
                Text("\(personas.count) shown")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .monospacedDigit()

                Spacer()

                Toggle("Archived", isOn: $showArchived)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .labelsHidden()
                    .help("Show archived personas")

                Button(action: addPersona) {
                    Label("New Persona", systemImage: "plus")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Divider()

            if personas.isEmpty {
                VStack(spacing: 16) {
                    ContentUnavailableView(
                        "No Personas",
                        systemImage: "person.3.sequence",
                        description: Text("Create a persona first so applications, templates, and AI workflows have a professional lane to work from.")
                    )
                    Button("Create Persona", action: addPersona)
                }
                .frame(maxHeight: .infinity)
            } else {
                List(personas, selection: $selectedPersonaID) { persona in
                    PersonaRow(persona: persona)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search personas")
    }
}

// Implements: V4B-F07-S02
private struct PersonaRow: View {
    let persona: Persona

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(persona.name)
                        .font(.headline)
                    if persona.isArchived {
                        StatusBadge(title: "Archived")
                    }
                    if !persona.isArchived && isSparse {
                        Image(systemName: "exclamationmark.circle")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .help("Add bullets and keywords to enable fit scoring for this persona")
                    }
                }
                if persona.headline.isEmpty == false {
                    Text(persona.headline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                HStack(spacing: 10) {
                    if persona.bullets.isEmpty == false {
                        Label("\(persona.bullets.count) bullet\(persona.bullets.count == 1 ? "" : "s")", systemImage: "text.quote")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    } else if !persona.isArchived {
                        Label("No bullets", systemImage: "text.quote")
                            .font(.caption)
                            .foregroundStyle(.orange.opacity(0.8))
                    }
                    if persona.keywords.isEmpty == false {
                        Label("\(persona.keywords.count) keyword\(persona.keywords.count == 1 ? "" : "s")", systemImage: "tag")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    if persona.targetSeniority.isEmpty == false {
                        Text(persona.targetSeniority)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer()

            if persona.resumeVersions.isEmpty == false {
                Image(systemName: "doc.fill")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 3)
            }
        }
        .padding(.vertical, 4)
    }

    private var isSparse: Bool {
        persona.bullets.isEmpty && persona.keywords.isEmpty
    }
}
