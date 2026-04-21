import AppKit
import Foundation
import PDFKit

extension AppPersistence {
    public static func importResumeFile(
        from sourceURL: URL,
        for personaID: UUID,
        as fileType: ResumeVersion.FileType
    ) throws -> ResumeVersion {
        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer { if accessing { sourceURL.stopAccessingSecurityScopedResource() } }

        let directory = resumesDirectory(for: personaID)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let resumeID = UUID()
        let destinationURL = directory.appendingPathComponent(
            "\(resumeID.uuidString).\(fileType.fileExtension)", isDirectory: false
        )

        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)

        let resumeVersion = ResumeVersion(
            id: resumeID,
            fileType: fileType,
            originalFileName: sourceURL.lastPathComponent,
            storedFileName: destinationURL.lastPathComponent,
            importedAt: .now
        )

        Task {
            if let text = extractedResumeText(for: resumeVersion, personaID: personaID) {
                if let vector = await VectorClient.shared.generateEmbedding(for: text) {
                    saveVector(vector, for: resumeVersion, personaID: personaID)
                }
                let aiClient = OllamaAIClient()
                if let profile = try? await aiClient.distillResume(text: text) {
                    saveStructuredProfile(profile, for: resumeVersion, personaID: personaID)
                }
            }
        }

        return resumeVersion
    }

    public static func resumeFileURL(for resumeVersion: ResumeVersion, personaID: UUID) -> URL? {
        guard !resumeVersion.storedFileName.isEmpty else { return nil }
        let fileURL = resumesDirectory(for: personaID).appendingPathComponent(resumeVersion.storedFileName, isDirectory: false)
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }

    static func extractedResumeText(for resumeVersion: ResumeVersion, personaID: UUID) -> String? {
        guard let fileURL = resumeFileURL(for: resumeVersion, personaID: personaID) else { return nil }
        switch resumeVersion.fileType {
        case .txt:
            return (try? String(contentsOf: fileURL, encoding: .utf8)).flatMap { trimmedText(from: $0) }
        case .doc:
            return extractDocText(from: fileURL)
        case .pdf:
            return extractPDFText(from: fileURL)
        }
    }

    static func deleteResumeFile(_ resumeVersion: ResumeVersion, for personaID: UUID) {
        guard !resumeVersion.storedFileName.isEmpty else { return }
        let directory = resumesDirectory(for: personaID)
        let paths = [
            directory.appendingPathComponent(resumeVersion.storedFileName, isDirectory: false),
            directory.appendingPathComponent("\(resumeVersion.id.uuidString).vector", isDirectory: false),
            directory.appendingPathComponent("\(resumeVersion.id.uuidString).distilled", isDirectory: false)
        ]
        do {
            for path in paths where FileManager.default.fileExists(atPath: path.path) {
                try FileManager.default.removeItem(at: path)
            }
        } catch {
            NSLog("RoleForge failed to delete resume or associated files: %@", error.localizedDescription)
        }
    }

    static func saveStructuredProfile(_ profile: ResumeVersion.StructuredProfile, for resumeVersion: ResumeVersion, personaID: UUID) {
        let url = resumesDirectory(for: personaID).appendingPathComponent("\(resumeVersion.id.uuidString).distilled", isDirectory: false)
        do {
            try JSONEncoder().encode(profile).write(to: url)
        } catch {
            NSLog("RoleForge failed to save distilled profile: %@", error.localizedDescription)
        }
    }

    static func loadStructuredProfile(for resumeVersion: ResumeVersion, personaID: UUID) -> ResumeVersion.StructuredProfile? {
        let url = resumesDirectory(for: personaID).appendingPathComponent("\(resumeVersion.id.uuidString).distilled", isDirectory: false)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ResumeVersion.StructuredProfile.self, from: data)
    }

    static func saveVector(_ vector: [Double], for resumeVersion: ResumeVersion, personaID: UUID) {
        let url = resumesDirectory(for: personaID).appendingPathComponent("\(resumeVersion.id.uuidString).vector", isDirectory: false)
        do {
            try JSONEncoder().encode(vector).write(to: url)
        } catch {
            NSLog("RoleForge failed to save vector: %@", error.localizedDescription)
        }
    }

    static func loadVector(for resumeVersion: ResumeVersion, personaID: UUID) -> [Double]? {
        let url = resumesDirectory(for: personaID).appendingPathComponent("\(resumeVersion.id.uuidString).vector", isDirectory: false)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode([Double].self, from: data)
    }

    private static func extractDocText(from fileURL: URL) -> String? {
        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [.documentType: NSAttributedString.DocumentType.docFormat]
        guard let attributed = try? NSAttributedString(url: fileURL, options: options, documentAttributes: nil) else { return nil }
        return trimmedText(from: attributed.string)
    }

    private static func extractPDFText(from fileURL: URL) -> String? {
        guard let document = PDFDocument(url: fileURL) else { return nil }
        let text = (0..<document.pageCount).compactMap { document.page(at: $0)?.string }.joined(separator: "\n")
        return trimmedText(from: text)
    }
}
