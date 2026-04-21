import SwiftUI

struct SettingsView: View {
    @Bindable var aiWorkspace: AIWorkspace

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Settings")
                        .font(.largeTitle.bold())
                    Text("V1 keeps settings narrow: the goal is to explain the active AI path and what it affects, not to expose a developer console.")
                        .foregroundStyle(.secondary)
                }

                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            OllamaStatusDot(status: aiWorkspace.ollamaStatus)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ollamaStatusTitle)
                                    .font(.headline)
                                Text(aiWorkspace.backendStatusSummary)
                                    .foregroundStyle(.secondary)
                                    .font(.callout)
                            }
                            Spacer()
                        }

                        HStack(spacing: 8) {
                            if aiWorkspace.ollamaStatus == .unreachable {
                                Button("Start Ollama") {
                                    Task { await aiWorkspace.startOllama() }
                                }
                                .buttonStyle(.borderedProminent)
                            }

                            Button("Check Status") {
                                Task { await aiWorkspace.checkOllamaHealth() }
                            }
                            .buttonStyle(.bordered)
                            .disabled(aiWorkspace.ollamaStatus == .starting)

                            if aiWorkspace.ollamaStatus == .starting {
                                ProgressView().controlSize(.small)
                            }
                        }

                        LabeledContent("Active Profile", value: aiWorkspace.activeProfileDisplayName)
                        Text(aiWorkspace.backend.limitationsSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                } label: {
                    Label("Ollama Local AI", systemImage: "cpu")
                }

                GroupBox("AI-Dependent Workflows") {
                    VStack(alignment: .leading, spacing: 10) {
                        SettingsCapabilityRow(
                            title: "Keyword Extraction",
                            availability: aiWorkspace.backend == .disabled ? "Falls back to lightweight local heuristics." : "Uses the active local model."
                        )
                        SettingsCapabilityRow(
                            title: "Grounded Resume Review",
                            availability: aiWorkspace.backend == .disabled ? "Unavailable without a live local backend." : "Available when a distilled resume exists."
                        )
                        SettingsCapabilityRow(
                            title: "Cover Letter Drafting",
                            availability: aiWorkspace.backend == .disabled ? "Uses the disabled placeholder draft path." : "Uses persona, template, job, and resume context with the active local model."
                        )
                        SettingsCapabilityRow(
                            title: "Persona AI Sync",
                            availability: aiWorkspace.backend == .disabled ? "Unavailable without a live local backend." : "Available after resume import when Ollama is reachable."
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                }

                GroupBox("V1 Scope Notes") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("RoleForge remains local-first. No account or cloud service is required for the core workflow.")
                        Text("If local AI is unavailable, you can still track applications, apply templates, manage attachments, save drafts, and export files.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                }
            }
            .padding(24)
        }
        .task {
            await aiWorkspace.checkOllamaHealth()
        }
    }

    private var ollamaStatusTitle: String {
        switch aiWorkspace.ollamaStatus {
        case .unknown: return "Ollama Local"
        case .running: return "Ollama Running"
        case .unreachable: return "Ollama Not Running"
        case .starting: return "Starting Ollama..."
        }
    }
}

private struct OllamaStatusDot: View {
    let status: AIWorkspace.OllamaStatus

    var body: some View {
        Circle()
            .fill(dotColor)
            .frame(width: 10, height: 10)
    }

    private var dotColor: Color {
        switch status {
        case .unknown: return .secondary
        case .running: return .green
        case .unreachable: return .red
        case .starting: return .orange
        }
    }
}

private struct SettingsCapabilityRow: View {
    let title: String
    let availability: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            Text(availability)
                .foregroundStyle(.secondary)
        }
    }
}
