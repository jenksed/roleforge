import SwiftUI

struct SettingsDetailView: View {
    @Bindable var aiWorkspace: AIWorkspace

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("AI Status")
                .font(.largeTitle.bold())
            Text(aiWorkspace.backendStatusSummary)
                .foregroundStyle(.secondary)

            Divider()

            LabeledContent("Backend", value: aiWorkspace.backend.title)
            LabeledContent("Availability", value: aiWorkspace.backend.availabilityLabel)
            LabeledContent("Profile", value: aiWorkspace.activeProfileDisplayName)

            if aiWorkspace.ollamaStatus == .unreachable {
                Button("Start Ollama") {
                    Task { await aiWorkspace.startOllama() }
                }
                .buttonStyle(.borderedProminent)
            }

            Text(aiWorkspace.backend.limitationsSummary)
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(24)
    }
}
