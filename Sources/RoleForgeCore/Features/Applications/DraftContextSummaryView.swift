import SwiftUI

struct DraftContextSummary: Equatable {
    let backendTitle: String
    let personaName: String
    let personaValueProposition: String
    let resumeSourceCount: Int
    let hasJobDescription: Bool
    let templateName: String?
    let templateTone: String?
    let templateInstructions: String?
}

struct DraftContextSummaryView: View {
    let summary: DraftContextSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            LabeledContent("Backend", value: summary.backendTitle)
            LabeledContent("Persona", value: summary.personaName)

            if summary.personaValueProposition.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Value Proposition")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(summary.personaValueProposition)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                }
            }

            LabeledContent("Job Description", value: summary.hasJobDescription ? "Present" : "Missing")
            LabeledContent(
                "Resume Context",
                value: "\(summary.resumeSourceCount) readable file\(summary.resumeSourceCount == 1 ? "" : "s")"
            )
            LabeledContent("Template", value: summary.templateName ?? "None")

            if let tone = summary.templateTone, tone.isEmpty == false {
                LabeledContent("Template Tone", value: tone)
            }

            if let instructions = summary.templateInstructions?.trimmingCharacters(in: .whitespacesAndNewlines),
               instructions.isEmpty == false {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Template Instructions")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(instructions)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                }
            }
        }
    }
}
