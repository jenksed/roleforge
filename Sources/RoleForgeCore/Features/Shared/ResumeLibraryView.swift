import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ResumeLibraryView: View {
    @State private var importType: ResumeVersion.FileType?
    @State private var isImporting = false
    @State private var importErrorMessage: String?
    @State private var pendingDeleteFileType: ResumeVersion.FileType?
    let persona: Persona
    let importResume: (URL, UUID, ResumeVersion.FileType) throws -> Void
    let deleteResume: (UUID, ResumeVersion.FileType) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(ResumeVersion.FileType.allCases) { fileType in
                ResumeUploadRow(
                    persona: persona,
                    fileType: fileType,
                    resumeVersion: persona.resumeVersions.first(where: { $0.fileType == fileType }),
                    missingTypesExist: persona.resumeVersions.isEmpty == false,
                    openResume: { openResume(for: fileType) },
                    uploadResume: { 
                        importType = fileType
                        isImporting = true
                    },
                    requestDeleteResume: { pendingDeleteFileType = fileType }
                )
            }
        }
        .fileImporter(
            isPresented: $isImporting,
            allowedContentTypes: allowedContentTypes,
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .alert("Resume Import Failed", isPresented: Binding(
            get: { importErrorMessage != nil },
            set: { isPresented in
                if isPresented == false {
                    importErrorMessage = nil
                }
            }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importErrorMessage ?? "Unknown error")
        }
        .confirmationDialog(
            "Delete this resume file?",
            isPresented: Binding(
                get: { pendingDeleteFileType != nil },
                set: { newValue in
                    if newValue == false {
                        pendingDeleteFileType = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Resume", role: .destructive) {
                if let pendingDeleteFileType {
                    deleteResume(persona.id, pendingDeleteFileType)
                    self.pendingDeleteFileType = nil
                }
            }

            Button("Cancel", role: .cancel) {
                pendingDeleteFileType = nil
            }
        } message: {
            Text("This permanently removes the stored resume file and its extracted artifacts for this persona.")
        }
    }

    private var allowedContentTypes: [UTType] {
        guard let importType else { return [] }

        switch importType {
        case .pdf:
            return [.pdf]
        case .doc:
            return [UTType(filenameExtension: "doc") ?? .data]
        case .txt:
            return [.plainText]
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        defer { importType = nil }
        guard let importType else { return }

        do {
            let urls = try result.get()
            guard let sourceURL = urls.first else { return }
            try importResume(sourceURL, persona.id, importType)
        } catch {
            importErrorMessage = error.localizedDescription
        }
    }

    private func openResume(for fileType: ResumeVersion.FileType) {
        guard let resumeVersion = persona.resumeVersions.first(where: { $0.fileType == fileType }),
              let fileURL = AppPersistence.resumeFileURL(for: resumeVersion, personaID: persona.id) else {
            importErrorMessage = "The stored file could not be found."
            return
        }

        NSWorkspace.shared.open(fileURL)
    }
}

private struct ResumeUploadRow: View {
    let persona: Persona
    let fileType: ResumeVersion.FileType
    let resumeVersion: ResumeVersion?
    let missingTypesExist: Bool
    let openResume: () -> Void
    let uploadResume: () -> Void
    let requestDeleteResume: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(fileType.title)
                    .font(.headline)
                Spacer()
                if let resumeVersion {
                    Text(resumeVersion.originalFileName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No file uploaded")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if resumeVersion == nil, missingTypesExist {
                Text("Missing \(fileType.title). Upload this format to complete the resume set for this persona.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Button(resumeVersion == nil ? "Upload \(fileType.title)" : "Replace \(fileType.title)",
                       systemImage: "square.and.arrow.down") {
                    uploadResume()
                }

                if let resumeVersion {
                    Button("Open", systemImage: "arrow.up.right.square") {
                        openResume()
                    }

                    Button("Delete", systemImage: "trash", role: .destructive) {
                        requestDeleteResume()
                    }

                    Spacer()

                    Text("Imported \(resumeVersion.importedAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    if AppPersistence.loadVector(for: resumeVersion, personaID: persona.id) != nil {
                        Label("Vectorized", systemImage: "bolt.shield.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Label("Not Indexed", systemImage: "bolt.shield")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if AppPersistence.loadStructuredProfile(for: resumeVersion, personaID: persona.id) != nil {
                        Label("Distilled", systemImage: "sparkles")
                            .font(.caption)
                            .foregroundStyle(.purple)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
