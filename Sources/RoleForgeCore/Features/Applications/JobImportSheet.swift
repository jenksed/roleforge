import SwiftUI

struct JobImportSheet: View {
    enum Mode {
        case createNew
        case updateExisting(applicationID: UUID)
    }

    @Environment(\.dismiss) private var dismiss

    let mode: Mode
    let importer: any JobImportClient
    let duplicateMatches: (ImportedJobPosting, UUID?) -> [ApplicationRecord]
    let createApplication: (ImportedJobPosting) -> Void
    let updateApplication: (ImportedJobPosting, ImportedFieldSet, UUID) -> Void
    let manualFallback: (URL) -> Void

    @State private var urlString = ""
    @State private var isLoading = false
    @State private var importFailure: JobImportFailureState?
    @State private var importedPosting: ImportedJobPosting?
    @State private var replacementFields = ImportedFieldSet()
    @State private var duplicateResults = [ApplicationRecord]()

    var body: some View {
        NavigationStack {
            Form {
                Section("Job URL") {
                    TextField("https://boards.greenhouse.io/company/jobs/12345", text: $urlString)

                    if let providerLabel = detectedProviderLabel {
                        LabeledContent("Detected Provider", value: providerLabel)
                    }

                    HStack {
                        Button("Import Job Posting", systemImage: "arrow.down.doc") {
                            Task {
                                await runImport()
                            }
                        }
                        .disabled(isLoading || normalizedURL == nil)

                        if isLoading {
                            ProgressView()
                        }
                    }

                    Text(importHelpText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let importFailure {
                    Section(importFailure.sectionTitle) {
                        Label(importFailure.message, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(importFailure.accentColor)

                        Text(importFailure.recoveryGuidance)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        if importFailure.preservesURL {
                            Label("Manual fallback will preserve the pasted URL so you do not have to start over.", systemImage: "link")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if let manualURL = normalizedURL {
                            Button(importFailure.manualActionTitle) {
                                manualFallback(manualURL)
                                dismiss()
                            }
                        }
                    }
                }

                if let posting = importedPosting {
                    let assessment = posting.assessment

                    Section("Review") {
                        LabeledContent("Provider", value: posting.source.title)
                        JobImportFieldRow(label: "Title", value: posting.title, confidence: assessment.titleConfidence)
                        JobImportFieldRow(label: "Company", value: posting.company, confidence: assessment.companyConfidence)
                        JobImportFieldRow(label: "Link", value: posting.sourceURL.absoluteString, confidence: assessment.linkConfidence)
                        JobImportFieldRow(
                            label: "Description",
                            value: posting.cleanedDescription,
                            confidence: assessment.descriptionConfidence,
                            multiline: true
                        )

                        if assessment.isWeakImport {
                            Label(
                                "This extraction looks incomplete. Review carefully before committing it.",
                                systemImage: "exclamationmark.triangle"
                            )
                            .foregroundStyle(.orange)
                        }
                    }

                    if duplicateResults.isEmpty == false {
                        Section("Possible Duplicates") {
                            Text("A similar application already exists. Review it before creating another record.")
                                .foregroundStyle(.secondary)

                            ForEach(duplicateResults) { application in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(application.title)
                                        .font(.headline)
                                    Text("\(application.company) · \(application.status.title)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    if case .updateExisting = mode {
                        Section("Replace Fields") {
                            Toggle("Role Title", isOn: $replacementFields.title)
                            Toggle("Company", isOn: $replacementFields.company)
                            Toggle("Link", isOn: $replacementFields.link)
                            Toggle("Job Description", isOn: $replacementFields.jobDescription)

                            Text("Use this to refresh only the parts of the current record you trust.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(navigationTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    if let posting = importedPosting {
                        Button(commitButtonTitle) {
                            commit(posting)
                        }
                    }
                }
            }
        }
        .frame(minWidth: 620, minHeight: 640)
    }

    private var detectedProvider: ImportedJobPosting.Source? {
        guard let normalizedURL else { return nil }
        return JobImportProviderDetector.detect(url: normalizedURL)
    }

    private var detectedProviderLabel: String? {
        guard normalizedURL != nil else { return nil }
        return detectedProvider?.title ?? "Unsupported"
    }

    private var normalizedURL: URL? {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme != nil,
              url.host != nil else {
            return nil
        }

        return url
    }

    private var navigationTitle: String {
        switch mode {
        case .createNew:
            "Import Application"
        case .updateExisting:
            "Refresh From URL"
        }
    }

    private var commitButtonTitle: String {
        switch mode {
        case .createNew:
            duplicateResults.isEmpty ? "Create Application" : "Create Anyway"
        case .updateExisting:
            "Update Application"
        }
    }

    private var manualFallbackButtonTitle: String {
        switch mode {
        case .createNew:
            "Create Manual Draft With Preserved Link"
        case .updateExisting:
            "Preserve Link On Current Application"
        }
    }

    private var importHelpText: String {
        "Supported V1 sources: Greenhouse, Indeed, and LinkedIn. Review before commit is required, and unsupported or failed imports should fall back to a manual path with the URL preserved."
    }

    @MainActor
    private func runImport() async {
        guard let url = normalizedURL else {
            importFailure = .invalidURL(mode: mode)
            return
        }

        isLoading = true
        importFailure = nil
        importedPosting = nil
        duplicateResults = []

        defer {
            isLoading = false
        }

        do {
            let posting = try await importer.importPosting(from: url)
            importedPosting = posting
            duplicateResults = duplicateMatches(posting, duplicateExclusionID)
        } catch let error as JobImportError {
            importFailure = .jobImport(error, mode: mode, provider: detectedProvider)
        } catch {
            importFailure = .generic(mode: mode, provider: detectedProvider)
        }
    }

    private var duplicateExclusionID: UUID? {
        switch mode {
        case .createNew:
            nil
        case .updateExisting(let applicationID):
            applicationID
        }
    }

    private func commit(_ posting: ImportedJobPosting) {
        switch mode {
        case .createNew:
            createApplication(posting)
        case .updateExisting(let applicationID):
            updateApplication(posting, replacementFields, applicationID)
        }

        dismiss()
    }
}

struct JobImportFailureState: Equatable {
    let sectionTitle: String
    let message: String
    let recoveryGuidance: String
    let manualActionTitle: String
    let preservesURL: Bool
    let accentColor: Color

    static func invalidURL(mode: JobImportSheet.Mode) -> JobImportFailureState {
        JobImportFailureState(
            sectionTitle: "Import Result",
            message: "Enter a valid absolute job URL before importing.",
            recoveryGuidance: "Use the full posting URL so RoleForge can detect the provider and preserve the link if import fails.",
            manualActionTitle: mode.manualFallbackTitle,
            preservesURL: false,
            accentColor: .orange
        )
    }

    static func jobImport(
        _ error: JobImportError,
        mode: JobImportSheet.Mode,
        provider: ImportedJobPosting.Source?
    ) -> JobImportFailureState {
        switch error {
        case .unsupportedURL:
            return JobImportFailureState(
                sectionTitle: "Unsupported Source",
                message: "This job URL is not supported yet.",
                recoveryGuidance: "V1 supports Greenhouse, Indeed, and LinkedIn only. Continue manually and RoleForge will keep the pasted link.",
                manualActionTitle: mode.manualFallbackTitle,
                preservesURL: true,
                accentColor: .orange
            )
        case .blockedBySite(let source):
            return JobImportFailureState(
                sectionTitle: "\(source.title) Import Blocked",
                message: "\(source.title) blocked extraction for this posting.",
                recoveryGuidance: "Use the manual path for this posting and keep the source URL attached so you can continue the application workflow without re-copying the link.",
                manualActionTitle: mode.manualFallbackTitle,
                preservesURL: true,
                accentColor: .orange
            )
        case .fetchFailed:
            let providerName = provider?.title ?? "This provider"
            return JobImportFailureState(
                sectionTitle: "Fetch Failed",
                message: "RoleForge could not fetch this posting.",
                recoveryGuidance: "\(providerName) may be unavailable, blocking automated fetches, or returning unstable markup. Continue manually and preserve the original URL.",
                manualActionTitle: mode.manualFallbackTitle,
                preservesURL: true,
                accentColor: .orange
            )
        case .parseFailed(let source):
            return JobImportFailureState(
                sectionTitle: "\(source.title) Parse Failed",
                message: "RoleForge could not parse this \(source.title) posting.",
                recoveryGuidance: "The posting page loaded, but the extracted fields were not trustworthy enough to create data automatically. Continue manually with the original link preserved.",
                manualActionTitle: mode.manualFallbackTitle,
                preservesURL: true,
                accentColor: .orange
            )
        case .emptyDescription(let source):
            return JobImportFailureState(
                sectionTitle: "\(source.title) Description Incomplete",
                message: "RoleForge found the \(source.title) posting, but the description was empty or incomplete.",
                recoveryGuidance: "Continue manually so you can keep the original link and paste the description yourself instead of creating a low-trust record.",
                manualActionTitle: mode.manualFallbackTitle,
                preservesURL: true,
                accentColor: .orange
            )
        }
    }

    static func generic(
        mode: JobImportSheet.Mode,
        provider: ImportedJobPosting.Source?
    ) -> JobImportFailureState {
        let providerName = provider?.title ?? "this"
        return JobImportFailureState(
            sectionTitle: "Import Result",
            message: "RoleForge could not import this job posting.",
            recoveryGuidance: "Something went wrong while checking \(providerName) import data. Continue manually and keep the URL attached so the failure does not force you to start over.",
            manualActionTitle: mode.manualFallbackTitle,
            preservesURL: true,
            accentColor: .orange
        )
    }
}

extension JobImportSheet.Mode {
    var manualFallbackTitle: String {
        switch self {
        case .createNew:
            "Create Manual Draft With Preserved Link"
        case .updateExisting:
            "Preserve Link On Current Application"
        }
    }
}

private struct JobImportFieldRow: View {
    let label: String
    let value: String
    let confidence: ImportedFieldConfidence
    var multiline = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.subheadline.weight(.semibold))

                Spacer()

                Text(confidence.title)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(chipColor.opacity(0.16), in: Capsule())
                    .foregroundStyle(chipColor)
            }

            Text(value.isEmpty ? "Missing" : value)
                .font(multiline ? .caption : .body)
                .foregroundStyle(value.isEmpty ? .secondary : .primary)
                .lineLimit(multiline ? 10 : 2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
    }

    private var chipColor: Color {
        switch confidence {
        case .confirmed:
            .green
        case .needsReview:
            .orange
        case .partial:
            .yellow
        }
    }
}
