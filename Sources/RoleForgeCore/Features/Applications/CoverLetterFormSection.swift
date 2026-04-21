import SwiftUI

struct CoverLetterFormSection: View {
    @Binding var application: ApplicationRecord
    let persona: Persona?
    let draftContextSummary: DraftContextSummary
    let coverLetterState: AsyncOperationState
    let exportedMessage: String?
    let onDraftCoverLetter: () -> Void
    let onReviewDraft: () -> Void
    let onExport: () -> Void

    var body: some View {
        Section("Cover Letter") {
            if persona != nil {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Uses persona, job description, and uploaded resume files.")
                            .foregroundStyle(.secondary)
                        if draftContextSummary.resumeSourceCount == 0 {
                            Text("Upload a readable PDF, DOC, or TXT resume to give the local backend direct resume text.")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        } else {
                            Text("\(draftContextSummary.resumeSourceCount) resume file\(draftContextSummary.resumeSourceCount == 1 ? "" : "s") currently provide extracted text to AI.")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }

                    Spacer()

                    Button("Draft Cover Letter", systemImage: "sparkles") {
                        onDraftCoverLetter()
                    }
                    .disabled(coverLetterState.isRunning || application.jobDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            } else {
                Text("Select a persona before drafting a cover letter.")
                    .foregroundStyle(.secondary)
            }

            DraftContextSummaryView(summary: draftContextSummary)

            AsyncFeedbackView(state: coverLetterState)

            if application.coverLetterDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("No generated cover letter yet.")
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(application.coverLetterDraft)
                        .lineLimit(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))

                    HStack {
                        Button("Review Draft", systemImage: "doc.text.magnifyingglass") {
                            onReviewDraft()
                        }

                        Spacer()

                        Text("\(application.coverLetterDraft.count) characters")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if application.coverLetterRationale.isEmpty == false {
                    Text(application.coverLetterRationale)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if let exportedMessage {
                Text(exportedMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if application.coverLetterVersions.isEmpty == false {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Saved Versions")
                        .font(.headline)

                    ForEach(application.coverLetterVersions.sorted(by: { $0.createdAt > $1.createdAt })) { version in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(version.createdAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.subheadline.weight(.semibold))
                                    Text(version.body)
                                        .lineLimit(3)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Button("Load") {
                                    application.coverLetterDraft = version.body
                                    application.coverLetterRationale = version.rationale
                                    application.coverLetterCitations = version.citations
                                    application.updatedAt = .now
                                }
                                .buttonStyle(.bordered)
                            }

                            if version.rationale.isEmpty == false {
                                Text(version.rationale)
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(12)
                        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }
}
