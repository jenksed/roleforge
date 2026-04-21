import AppKit
import Foundation
import PDFKit

public struct AppSnapshot: Codable, Sendable {
    public var personas: [Persona]
    public var applications: [ApplicationRecord]
    public var templates: [WorkflowTemplate]
    public var hasSeenWorkflowGuide: Bool
    public var dismissedRecommendationIDs: Set<UUID>

    public init(
        personas: [Persona],
        applications: [ApplicationRecord],
        templates: [WorkflowTemplate],
        hasSeenWorkflowGuide: Bool = false,
        dismissedRecommendationIDs: Set<UUID> = []
    ) {
        self.personas = personas
        self.applications = applications
        self.templates = templates
        self.hasSeenWorkflowGuide = hasSeenWorkflowGuide
        self.dismissedRecommendationIDs = dismissedRecommendationIDs
    }

    public enum CodingKeys: String, CodingKey {
        case personas
        case applications
        case templates
        case hasSeenWorkflowGuide
        case dismissedRecommendationIDs
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        personas = try container.decodeIfPresent([Persona].self, forKey: .personas) ?? []
        applications = try container.decodeIfPresent([ApplicationRecord].self, forKey: .applications) ?? []
        templates = try container.decodeIfPresent([WorkflowTemplate].self, forKey: .templates) ?? []
        hasSeenWorkflowGuide = try container.decodeIfPresent(Bool.self, forKey: .hasSeenWorkflowGuide) ?? false
        dismissedRecommendationIDs = try container.decodeIfPresent(Set<UUID>.self, forKey: .dismissedRecommendationIDs) ?? []
    }
}

public enum AppPersistence {
    static let testingBaseURLLock = NSLock()
    nonisolated(unsafe) static var testingBaseURLOverride: URL?

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public static func loadSnapshot() -> AppSnapshot? {
        guard let data = try? Data(contentsOf: snapshotURL) else {
            return nil
        }

        do {
            return try decoder.decode(AppSnapshot.self, from: data)
        } catch {
            NSLog("RoleForge failed to decode snapshot — starting empty. Error: %@", error.localizedDescription)
            return nil
        }
    }

    public static func saveSnapshot(
        personas: [Persona],
        applications: [ApplicationRecord],
        templates: [WorkflowTemplate],
        hasSeenWorkflowGuide: Bool = false,
        dismissedRecommendationIDs: Set<UUID> = []
    ) {
        let snapshot = AppSnapshot(
            personas: personas,
            applications: applications,
            templates: templates,
            hasSeenWorkflowGuide: hasSeenWorkflowGuide,
            dismissedRecommendationIDs: dismissedRecommendationIDs
        )

        do {
            try FileManager.default.createDirectory(
                at: snapshotURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )

            let data = try encoder.encode(snapshot)
            try data.write(to: snapshotURL, options: .atomic)
        } catch {
            NSLog("RoleForge failed to save snapshot: %@", error.localizedDescription)
        }
    }

    @MainActor
    @discardableResult
    public static func exportCoverLetter(
        body: String,
        suggestedFileName: String
    ) -> URL? {
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = suggestedFileName
        panel.allowedContentTypes = [.plainText]

        guard panel.runModal() == .OK, let url = panel.url else {
            return nil
        }

        do {
            try writeCoverLetter(body, to: url)
            return url
        } catch {
            NSLog("RoleForge failed to export cover letter: %@", error.localizedDescription)
            return nil
        }
    }

    public static func writeCoverLetter(
        _ body: String,
        to destinationURL: URL
    ) throws {
        try body.write(to: destinationURL, atomically: true, encoding: .utf8)
    }

    static func exportedCoverLetterBodyForTesting(
        _ body: String,
        suggestedFileName: String
    ) throws -> String {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: temporaryDirectory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: temporaryDirectory)
        }

        let exportURL = temporaryDirectory.appendingPathComponent(suggestedFileName, isDirectory: false)
        try writeCoverLetter(body, to: exportURL)
        return try String(contentsOf: exportURL, encoding: .utf8)
    }

    static var snapshotURL: URL {
        baseURL
            .appendingPathComponent("RoleForge", isDirectory: true)
            .appendingPathComponent("snapshot.json", isDirectory: false)
    }

    static func resumesDirectory(for personaID: UUID) -> URL {
        baseURL
            .appendingPathComponent("RoleForge", isDirectory: true)
            .appendingPathComponent("resumes", isDirectory: true)
            .appendingPathComponent(personaID.uuidString, isDirectory: true)
    }

    static func attachmentsDirectory(for applicationID: UUID) -> URL {
        baseURL
            .appendingPathComponent("RoleForge", isDirectory: true)
            .appendingPathComponent("attachments", isDirectory: true)
            .appendingPathComponent(applicationID.uuidString, isDirectory: true)
    }

    static var baseURL: URL {
        if let testingBaseURLOverride {
            return testingBaseURLOverride
        }

        if let override = ProcessInfo.processInfo.environment["ROLEFORGE_APP_SUPPORT_DIR"],
           override.isEmpty == false {
            return URL(fileURLWithPath: override, isDirectory: true)
        }

        return FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    }

    static func trimmedText(from text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
