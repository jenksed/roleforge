import SwiftUI

struct ResumeVersionsFormSection: View {
    let application: ApplicationRecord
    let persona: Persona?
    let reviewState: AsyncOperationState
    let onRunReview: (ResumeVersion) -> Void

    var body: some View {
        Section("Resume Versions") {
            let resumeVersions = persona?.resumeVersions ?? []

            if resumeVersions.isEmpty {
                Text("No stored resume versions for the selected persona.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(resumeVersions, id: \.id) { resume in
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(resume.fileType.title)
                                .font(.headline)
                            Text(resume.originalFileName)
                                .foregroundStyle(.secondary)
                            Text("Imported \(resume.importedAt.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }

                        Spacer()

                        if let personaID = application.personaID,
                           AppPersistence.loadStructuredProfile(for: resume, personaID: personaID) != nil {
                            Button {
                                onRunReview(resume)
                            } label: {
                                Text("Run AI Review")
                            }
                            .buttonStyle(.bordered)
                            .disabled(reviewState.isRunning)
                        } else {
                            Text("Not Distilled")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)

                    AsyncFeedbackView(state: reviewState)
                        .padding(.top, 4)
                }
            }
        }
        .overlay {
            if reviewState.isRunning {
                ZStack {
                    Color.black.opacity(0.1)
                    ProgressView("Analyzing Fit…")
                        .padding()
                        .background(.background, in: RoundedRectangle(cornerRadius: 8))
                }
                .ignoresSafeArea()
            }
        }
    }
}
