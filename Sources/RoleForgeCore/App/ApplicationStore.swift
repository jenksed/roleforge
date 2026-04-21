import Foundation
import Observation

@MainActor
@Observable
final class ApplicationStore {
    var applications: [ApplicationRecord] {
        didSet { onChange?() }
    }

    var onChange: (() -> Void)?

    init(applications: [ApplicationRecord]) {
        self.applications = applications
    }

    func addNew(personaID: UUID?, link: String? = nil) -> UUID {
        let application = ApplicationRecord(
            company: "New Company",
            title: "Target Role",
            link: link ?? "",
            status: .prospect,
            personaID: personaID
        )
        applications.insert(application, at: 0)
        return application.id
    }

    func create(from posting: ImportedJobPosting) -> UUID {
        let application = ApplicationRecord(
            company: posting.company,
            title: posting.title,
            link: posting.sourceURL.absoluteString,
            jobDescription: posting.cleanedDescription,
            status: .prospect
        )
        applications.insert(application, at: 0)
        return application.id
    }

    func update(id: UUID, from posting: ImportedJobPosting, replacing fields: ImportedFieldSet) {
        guard let index = applications.firstIndex(where: { $0.id == id }) else { return }
        if fields.title { applications[index].title = posting.title }
        if fields.company { applications[index].company = posting.company }
        if fields.link { applications[index].link = posting.sourceURL.absoluteString }
        if fields.jobDescription {
            applications[index].jobDescription = posting.cleanedDescription
            applications[index].extractedKeywords = []
        }
        applications[index].updatedAt = .now
    }

    func updateStatus(_ status: ApplicationStatus, for id: UUID) {
        guard let index = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[index].updateStatus(status)
        applications[index].updatedAt = .now
    }

    func archive(id: UUID) {
        guard let index = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[index].isArchived = true
        applications[index].updatedAt = .now
    }

    func restore(id: UUID) {
        guard let index = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[index].isArchived = false
        applications[index].updatedAt = .now
    }

    func delete(id: UUID) {
        guard let index = applications.firstIndex(where: { $0.id == id }) else { return }
        let attachments = applications[index].attachments
        for attachment in attachments {
            AppPersistence.deleteAttachmentFile(attachment, for: id)
        }
        applications.remove(at: index)
    }

    func appendNote(_ text: String, to id: UUID) {
        guard let index = applications.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if applications[index].notes.isEmpty {
            applications[index].notes = trimmed
        } else {
            applications[index].notes += "\n\n" + trimmed
        }
        applications[index].updatedAt = .now
    }

    func importAttachment(from sourceURL: URL, for applicationID: UUID) throws {
        let imported = try AppPersistence.importAttachmentFile(from: sourceURL, for: applicationID)
        guard let index = applications.firstIndex(where: { $0.id == applicationID }) else { return }
        applications[index].attachments.append(imported)
        applications[index].attachments.sort { $0.importedAt > $1.importedAt }
        applications[index].updatedAt = .now
    }

    func deleteAttachment(_ attachmentID: UUID, for applicationID: UUID) {
        guard let appIndex = applications.firstIndex(where: { $0.id == applicationID }),
              let attachment = applications[appIndex].attachments.first(where: { $0.id == attachmentID })
        else { return }
        AppPersistence.deleteAttachmentFile(attachment, for: applicationID)
        applications[appIndex].attachments.removeAll { $0.id == attachmentID }
        applications[appIndex].updatedAt = .now
    }

    func nullifyPersona(_ personaID: UUID) {
        for index in applications.indices where applications[index].personaID == personaID {
            applications[index].personaID = nil
            applications[index].updatedAt = .now
        }
    }

    func duplicates(for posting: ImportedJobPosting, excluding applicationID: UUID? = nil) -> [ApplicationRecord] {
        let normalizedTitle = normalized(posting.title)
        let normalizedCompany = normalized(posting.company)
        let normalizedLink = normalizeLink(posting.sourceURL.absoluteString)

        return applications.filter { application in
            if let applicationID, application.id == applicationID { return false }
            let linkMatches = !normalizedLink.isEmpty && normalizeLink(application.link) == normalizedLink
            let titleMatches = normalized(application.title) == normalizedTitle
            let companyMatches = normalized(application.company) == normalizedCompany
            return linkMatches || (titleMatches && companyMatches)
        }
    }

    private func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).localizedLowercase
    }

    private func normalizeLink(_ value: String) -> String {
        guard let url = URL(string: value.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = url.host?.localizedLowercase else {
            return value.trimmingCharacters(in: .whitespacesAndNewlines).localizedLowercase
        }
        let path = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return "\(host)/\(path)".localizedLowercase
    }
}
