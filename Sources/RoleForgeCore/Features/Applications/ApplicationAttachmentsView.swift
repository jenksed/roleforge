import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ApplicationAttachmentsView: View {
    @State private var isImporting = false
    @State private var importErrorMessage: String?
    @State private var pendingDeleteAttachmentID: UUID?

    let application: ApplicationRecord
    let importAttachment: (URL, UUID) throws -> Void
    let deleteAttachment: (UUID, UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Application attachments are job-specific files such as tailored resumes, exported letters, job packets, or supporting materials. They stay separate from persona resume assets.")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Button("Add Attachment", systemImage: "paperclip") {
                    isImporting = true
                }

                Spacer()

                Text("\(application.attachments.count) file\(application.attachments.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if application.attachments.isEmpty {
                ContentUnavailableView(
                    "No Application Attachments",
                    systemImage: "paperclip",
                    description: Text("Attach tailored resumes, exported letters, job packets, or other job-specific materials here.")
                )
            } else {
                ForEach(application.attachments.sorted(by: { $0.importedAt > $1.importedAt })) { attachment in
                    ApplicationAttachmentRow(
                        applicationID: application.id,
                        attachment: attachment,
                        openAttachment: { openAttachment(attachment) },
                        requestDelete: { pendingDeleteAttachmentID = attachment.id }
                    )
                }
            }
        }
        .fileImporter(
            isPresented: $isImporting,
            allowedContentTypes: [.item],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .alert("Attachment Import Failed", isPresented: Binding(
            get: { importErrorMessage != nil },
            set: { newValue in
                if newValue == false {
                    importErrorMessage = nil
                }
            }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importErrorMessage ?? "Unknown error")
        }
        .confirmationDialog(
            "Delete this attachment?",
            isPresented: Binding(
                get: { pendingDeleteAttachmentID != nil },
                set: { newValue in
                    if newValue == false {
                        pendingDeleteAttachmentID = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Attachment", role: .destructive) {
                if let pendingDeleteAttachmentID {
                    deleteAttachment(pendingDeleteAttachmentID, application.id)
                    self.pendingDeleteAttachmentID = nil
                }
            }

            Button("Cancel", role: .cancel) {
                pendingDeleteAttachmentID = nil
            }
        } message: {
            Text("This removes the stored application-scoped file from RoleForge.")
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            guard let sourceURL = urls.first else { return }
            try importAttachment(sourceURL, application.id)
        } catch {
            importErrorMessage = error.localizedDescription
        }
    }

    private func openAttachment(_ attachment: ApplicationRecord.ApplicationAttachment) {
        guard let fileURL = AppPersistence.attachmentFileURL(for: attachment, applicationID: application.id) else {
            importErrorMessage = "The stored attachment could not be found."
            return
        }

        NSWorkspace.shared.open(fileURL)
    }
}

private struct ApplicationAttachmentRow: View {
    let applicationID: UUID
    let attachment: ApplicationRecord.ApplicationAttachment
    let openAttachment: () -> Void
    let requestDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(attachment.originalFileName)
                        .font(.headline)

                    Text(fileSubtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if AppPersistence.attachmentFileURL(for: attachment, applicationID: applicationID) != nil {
                    Label("Stored", systemImage: "checkmark.circle")
                        .font(.caption)
                        .foregroundStyle(.green)
                } else {
                    Label("Missing File", systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            HStack {
                Button("Open", systemImage: "arrow.up.right.square") {
                    openAttachment()
                }

                Button("Delete", systemImage: "trash", role: .destructive) {
                    requestDelete()
                }

                Spacer()

                Text("Added \(attachment.importedAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var fileSubtitle: String {
        let fileExtension = URL(fileURLWithPath: attachment.originalFileName).pathExtension.uppercased()
        if fileExtension.isEmpty {
            return "Application-scoped file"
        }

        return "\(fileExtension) attachment"
    }
}
