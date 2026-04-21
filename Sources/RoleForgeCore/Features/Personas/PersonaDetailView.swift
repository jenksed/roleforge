import SwiftUI

struct PersonaDetailView: View {
    @State private var isShowingDeleteConfirmation = false
    @State private var isSyncingResume = false
    @State private var syncStatusMessage: String?
    @State private var syncStatusIsError = false
    @Binding var persona: Persona
    let applicationCount: Int
    let navigateToApplications: () -> Void
    let importResume: (URL, UUID, ResumeVersion.FileType) throws -> Void
    let deleteResume: (UUID, ResumeVersion.FileType) -> Void
    let archivePersona: () -> Void
    let restorePersona: () -> Void
    let deletePersona: () -> Void
    let syncWithResume: (ResumeVersion) async -> AppStore.PersonaSyncResult

    var body: some View {
        Form {
            if !persona.hasSeenPositioningNudge && persona.valueProposition.isEmpty && persona.coreNarrative.isEmpty {
                Section {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 28)
                            .padding(.top, 2)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Set your lane positioning")
                                .font(.subheadline.weight(.semibold))
                            Text("A Value Proposition and Core Narrative anchor AI drafting to this lane's distinct story — drafts will open with your framing, not a generic one.")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 8) {
                                Button("Add Positioning") {
                                    persona.hasSeenPositioningNudge = true
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                                Button("Later") {
                                    persona.hasSeenPositioningNudge = true
                                }
                                .buttonStyle(.borderless)
                                .controlSize(.small)
                                .foregroundStyle(.secondary)
                            }
                            .padding(.top, 2)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }

            Section("Identity") {
                if applicationCount > 0 {
                    Button {
                        navigateToApplications()
                    } label: {
                        Label(
                            "Used by \(applicationCount) application\(applicationCount == 1 ? "" : "s")",
                            systemImage: "briefcase"
                        )
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.plain)
                }

                HStack {
                    VStack(alignment: .leading) {
                        TextField("Name", text: $persona.name)
                        TextField("Headline", text: $persona.headline)
                        TextField("Target Seniority", text: $persona.targetSeniority)
                    }
                    
                    if let latestResume = persona.resumeVersions.first {
                        Spacer()
                        Button {
                            Task {
                                await runAISync(using: latestResume)
                            }
                        } label: {
                            if isSyncingResume {
                                ProgressView()
                                    .controlSize(.small)
                            } else {
                                Label("AI Sync", systemImage: "sparkles")
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(isSyncingResume)
                        .help("Auto-populate details from the latest resume")
                    }
                }

                if let syncStatusMessage {
                    Text(syncStatusMessage)
                        .font(.caption)
                        .foregroundStyle(syncStatusIsError ? .red : .secondary)
                }
            }

            Section("Summary") {
                TextEditor(text: $persona.summary)
                    .frame(minHeight: 120)
            }

            Section("Lane Positioning") {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Value Proposition")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    TextEditor(text: $persona.valueProposition)
                        .frame(minHeight: 80)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Core Narrative")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    TextEditor(text: $persona.coreNarrative)
                        .frame(minHeight: 80)
                }
                TextField("Tone & Emphasis (e.g. Strategic, Technical, Operational)", text: $persona.tonePreferences)
            }

            Section("Keywords") {
                TokenEditor(
                    title: "Keywords",
                    values: Binding(
                        get: { persona.keywords.joined(separator: ", ") },
                        set: { persona.keywords = $0.csvTokens }
                    )
                )

                TokenEditor(
                    title: "Target Industries",
                    values: Binding(
                        get: { persona.targetIndustries.joined(separator: ", ") },
                        set: { persona.targetIndustries = $0.csvTokens }
                    )
                )
            }

            if persona.keywords.isEmpty == false {
                Section("Keyword Coverage") {
                    KeywordGapView(keywords: persona.keywords, bullets: persona.bullets)
                }
            }

            Section("Bullet Bank") {
                ForEach($persona.bullets) { $bullet in
                    VStack(alignment: .leading, spacing: 8) {
                        TextEditor(text: $bullet.text)
                            .frame(minHeight: 72)

                        TokenEditor(
                            title: "Tags",
                            values: Binding(
                                get: { bullet.tags.joined(separator: ", ") },
                                set: { bullet.tags = $0.csvTokens }
                            )
                        )
                    }
                    .padding(.vertical, 4)
                }

                Button("Add Bullet", systemImage: "plus") {
                    persona.bullets.append(AchievementBullet(text: ""))
                }
            }

            Section("Resume Versions") {
                ResumeLibraryView(
                    persona: persona,
                    importResume: importResume,
                    deleteResume: deleteResume
                )
            }

            Section("Record Actions") {
                LabeledContent("State", value: persona.isArchived ? "Archived" : "Active")

                Button(persona.isArchived ? "Restore Persona" : "Archive Persona",
                       systemImage: persona.isArchived ? "arrow.uturn.backward.circle" : "archivebox") {
                    if persona.isArchived {
                        restorePersona()
                    } else {
                        archivePersona()
                    }
                }

                Button("Delete Persona", systemImage: "trash", role: .destructive) {
                    isShowingDeleteConfirmation = true
                }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog(
            "Delete this persona?",
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Persona", role: .destructive) {
                deletePersona()
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently removes the persona and unassigns it from linked applications.")
        }
    }

    @MainActor
    private func runAISync(using resume: ResumeVersion) async {
        isSyncingResume = true
        syncStatusMessage = nil
        syncStatusIsError = false
        defer { isSyncingResume = false }

        let result = await syncWithResume(resume)
        syncStatusMessage = result.message
        syncStatusIsError = result.isError
    }
}

private struct KeywordGapView: View {
    let keywords: [String]
    let bullets: [AchievementBullet]

    var body: some View {
        let report = KeywordGapAnalyzer.analyze(keywords: keywords, bullets: bullets)

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                Label("\(report.coveredCount) covered", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.callout.weight(.medium))
                Label("\(report.missingCount) gap\(report.missingCount == 1 ? "" : "s")", systemImage: "exclamationmark.circle.fill")
                    .foregroundStyle(report.missingCount > 0 ? .orange : .secondary)
                    .font(.callout.weight(.medium))
            }

            if report.missing.isEmpty == false {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Not covered by any bullet — add evidence:")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    KeywordChipCloud(keywords: report.missing, color: .orange)
                }
            }

            if report.covered.isEmpty == false {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Supported by at least one bullet:")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    KeywordChipCloud(keywords: report.covered, color: .green)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private struct KeywordChipCloud: View {
    let keywords: [String]
    let color: Color

    var body: some View {
        WrapLayout(horizontalSpacing: 6, verticalSpacing: 6) {
            ForEach(keywords, id: \.self) { keyword in
                Text(keyword)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(color.opacity(0.12), in: Capsule())
                    .foregroundStyle(color)
            }
        }
    }
}

private struct TokenEditor: View {
    let title: String
    @Binding var values: String

    var body: some View {
        TextField(title, text: $values)
    }
}

private extension String {
    var csvTokens: [String] {
        split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
