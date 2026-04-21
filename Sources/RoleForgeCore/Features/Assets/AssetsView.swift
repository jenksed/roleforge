import SwiftUI

struct AssetsView: View {
    let personas: [Persona]
    @Binding var selectedPersonaID: Persona.ID?

    var body: some View {
        VStack(spacing: 0) {
            SectionExplanation(
                text: "Resume files stored per persona lane. Upload PDF, DOC, or TXT versions here so AI features can extract text and ground cover letters in your actual resume content."
            )
            Divider()
            List(personas, selection: $selectedPersonaID) { persona in
            VStack(alignment: .leading, spacing: 6) {
                Text(persona.name)
                    .font(.headline)

                Text(summary(for: persona))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(.vertical, 4)
        }
        }
    }

    private func summary(for persona: Persona) -> String {
        let uploadedTypes = Set(persona.resumeVersions.map(\.fileType))
        let missingTypes = ResumeVersion.FileType.allCases.filter { uploadedTypes.contains($0) == false }

        if uploadedTypes.isEmpty {
            return "No resume files uploaded yet."
        }

        if missingTypes.isEmpty {
            return "All three resume formats are uploaded."
        }

        let missingLabel = missingTypes.map(\.title).joined(separator: ", ")
        return "Missing: \(missingLabel)"
    }
}

struct AssetsDetailView: View {
    @Binding var persona: Persona
    let importResume: (URL, UUID, ResumeVersion.FileType) throws -> Void
    let deleteResume: (UUID, ResumeVersion.FileType) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(persona.name)
                        .font(.largeTitle.bold())
                    Text("Review and manage uploaded resume files outside the Personas workflow.")
                        .foregroundStyle(.secondary)
                }

                GroupBox("Resume Library") {
                    ResumeLibraryView(
                        persona: persona,
                        importResume: importResume,
                        deleteResume: deleteResume
                    )
                        .padding(.top, 8)
                }

                if missingTypes.isEmpty == false {
                    GroupBox("Missing Formats") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("This persona is still missing: \(missingTypes.map(\.title).joined(separator: ", "))")
                            Text("Upload the missing format directly here. Automatic format conversion is not implemented yet.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                    }
                }
            }
            .padding(24)
        }
    }

    private var missingTypes: [ResumeVersion.FileType] {
        let uploadedTypes = Set(persona.resumeVersions.map(\.fileType))
        return ResumeVersion.FileType.allCases.filter { uploadedTypes.contains($0) == false }
    }
}
