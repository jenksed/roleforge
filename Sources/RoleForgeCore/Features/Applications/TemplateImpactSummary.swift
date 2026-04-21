import SwiftUI

struct TemplateImpactSummary: View {
    let impact: TemplateApplicationImpact
    let defaultPersonaName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Application Impact")
                .font(.subheadline.weight(.semibold))

            if impact.hasChanges {
                if impact.assignsDefaultPersona {
                    Label(
                        "Assigns default persona: \(defaultPersonaName ?? "Selected Template Persona")",
                        systemImage: "person.crop.circle.badge.plus"
                    )
                }

                if impact.appendsNotes {
                    Label(
                        impact.preservesExistingNotes
                            ? "Appends reusable notes without overwriting your current notes."
                            : "Adds reusable notes to this application.",
                        systemImage: "note.text.badge.plus"
                    )

                    if let notesPreview = impact.notesPreview {
                        Text(notesPreview)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(4)
                    }
                }
            } else {
                Label("This application already includes this template's reusable defaults.", systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
    }
}
