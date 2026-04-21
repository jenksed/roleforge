import Foundation

extension AppPersistence {
    public static func importAttachmentFile(
        from sourceURL: URL,
        for applicationID: UUID
    ) throws -> ApplicationRecord.ApplicationAttachment {
        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer { if accessing { sourceURL.stopAccessingSecurityScopedResource() } }

        let directory = attachmentsDirectory(for: applicationID)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let attachmentID = UUID()
        let ext = sourceURL.pathExtension
        let storedName = ext.isEmpty ? attachmentID.uuidString : "\(attachmentID.uuidString).\(ext)"
        let destinationURL = directory.appendingPathComponent(storedName, isDirectory: false)

        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)

        return ApplicationRecord.ApplicationAttachment(
            id: attachmentID,
            originalFileName: sourceURL.lastPathComponent,
            storedFileName: storedName,
            importedAt: .now
        )
    }

    public static func attachmentFileURL(
        for attachment: ApplicationRecord.ApplicationAttachment,
        applicationID: UUID
    ) -> URL? {
        guard attachment.storedFileName.isEmpty == false else { return nil }
        let fileURL = attachmentsDirectory(for: applicationID).appendingPathComponent(attachment.storedFileName, isDirectory: false)
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }

    static func deleteAttachmentFile(
        _ attachment: ApplicationRecord.ApplicationAttachment,
        for applicationID: UUID
    ) {
        guard attachment.storedFileName.isEmpty == false else { return }
        let fileURL = attachmentsDirectory(for: applicationID).appendingPathComponent(attachment.storedFileName, isDirectory: false)
        do {
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }
        } catch {
            NSLog("RoleForge failed to delete application attachment: %@", error.localizedDescription)
        }
    }
}
