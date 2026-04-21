import SwiftUI

struct CoverLetterReviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var application: ApplicationRecord
    let persona: Persona?
    let draftContextSummary: DraftContextSummary
    let exportDraft: @MainActor () -> Void

    @State private var isShowingExportWarning = false

    private var sourceEvidence: [(referenceID: String, bulletText: String)] {
        guard let persona else { return [] }
        return application.coverLetterCitations
            .sorted {
                let n1 = Int($0.key.components(separatedBy: "#").last ?? "") ?? 0
                let n2 = Int($1.key.components(separatedBy: "#").last ?? "") ?? 0
                return n1 < n2
            }
            .compactMap { referenceID, bulletID in
                guard let bullet = persona.bullets.first(where: { $0.id == bulletID }) else { return nil }
                return (referenceID: referenceID, bulletText: bullet.text)
            }
    }

    var body: some View {
        let unsupportedClaims = HallucinationDetector.scan(
            body: application.coverLetterDraft,
            citations: application.coverLetterCitations
        )

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Review Cover Letter")
                        .font(.largeTitle.bold())
                    Text("Edit the generated draft, then save a version or export it.")
                        .foregroundStyle(.secondary)
                }

                GroupBox("Draft Context") {
                    DraftContextSummaryView(summary: draftContextSummary)
                        .padding(.top, 8)
                }

                GroupBox("Draft") {
                    TextEditor(text: $application.coverLetterDraft)
                        .frame(minHeight: 320)
                        .padding(.top, 8)
                }

                if application.coverLetterRationale.isEmpty == false {
                    GroupBox {
                        Text(application.coverLetterRationale)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 8)
                    } label: {
                        Label("Why This Choice", systemImage: "lightbulb")
                    }
                }

                if sourceEvidence.isEmpty == false {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(sourceEvidence, id: \.referenceID) { item in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("[\(item.referenceID)]")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                    Text(item.bulletText)
                                        .font(.callout)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .padding(10)
                                .background(.background.tertiary, in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(.top, 8)
                    } label: {
                        Label("Source Evidence", systemImage: "link.circle")
                    }
                }

                if unsupportedClaims.isEmpty == false {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("The following sentences contain metrics or achievement language without a citation. Verify they are grounded in your actual experience before exporting.")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            ForEach(unsupportedClaims) { claim in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(.orange)
                                        .font(.caption)
                                        .padding(.top, 2)
                                    Text(claim.sentence)
                                        .font(.callout)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .padding(.top, 8)
                    } label: {
                        Label("Unsupported Claims (\(unsupportedClaims.count))", systemImage: "exclamationmark.shield")
                            .foregroundStyle(.orange)
                    }
                }

                if application.coverLetterVersions.isEmpty == false {
                    GroupBox("Version History") {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(application.coverLetterVersions.sorted(by: { $0.createdAt > $1.createdAt })) { version in
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(version.createdAt.formatted(date: .abbreviated, time: .shortened))
                                            .font(.subheadline.weight(.semibold))
                                        Text(version.body)
                                            .lineLimit(4)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                    Button("Load") {
                                        application.coverLetterDraft = version.body
                                        application.coverLetterRationale = version.rationale
                                        application.coverLetterCitations = version.citations
                                        application.updatedAt = .now
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .padding(24)
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Done") {
                    application.updatedAt = .now
                    dismiss()
                }
            }

            ToolbarItemGroup(placement: .confirmationAction) {
                Button("Export") {
                    if unsupportedClaims.isEmpty {
                        exportDraft()
                    } else {
                        isShowingExportWarning = true
                    }
                }
                .disabled(application.coverLetterDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button("Save Version") {
                    saveCurrentVersion()
                }
                .disabled(application.coverLetterDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .confirmationDialog(
            "Export with unsupported claims?",
            isPresented: $isShowingExportWarning,
            titleVisibility: .visible
        ) {
            Button("Export Anyway") { exportDraft() }
            Button("Review First", role: .cancel) {}
        } message: {
            Text("This draft contains sentences with metrics or achievements that could not be traced to your persona evidence. Review the Unsupported Claims section before exporting.")
        }
    }

    private func saveCurrentVersion() {
        let version = ApplicationRecord.CoverLetterVersion(
            body: application.coverLetterDraft,
            rationale: application.coverLetterRationale,
            citations: application.coverLetterCitations
        )
        application.coverLetterVersions.insert(version, at: 0)
        application.updatedAt = .now
    }
}
