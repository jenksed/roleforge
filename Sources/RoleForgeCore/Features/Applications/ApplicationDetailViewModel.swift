import SwiftUI

@MainActor
@Observable
final class ApplicationDetailViewModel {
    enum ActiveSheet: Identifiable {
        case resumeReview(GroundedReview)
        case coverLetterReview

        var id: String {
            switch self {
            case .resumeReview(let review): "resume-\(review.id)"
            case .coverLetterReview: "cover-letter-review"
            }
        }
    }

    var bulletSearchState: AsyncOperationState = .idle
    var keywordState: AsyncOperationState = .idle
    var coverLetterState: AsyncOperationState = .idle
    var reviewState: AsyncOperationState = .idle
    var bulletSearchQuery = ""
    var bulletMatches = [AIWorkspace.BulletMatch]()
    var activeSheet: ActiveSheet?
    var exportedCoverLetterMessage: String?
    var isShowingImportSheet = false
    var isShowingDeleteConfirmation = false

    func extractKeywords(from jobDescription: String, using aiWorkspace: AIWorkspace) async -> [String]? {
        keywordState = .running(message: "Extracting keywords…")
        switch await aiWorkspace.extractKeywordsWithFeedback(from: jobDescription) {
        case .success(let keywords):
            keywordState = .succeeded(message: "\(keywords.count) keyword\(keywords.count == 1 ? "" : "s") extracted.")
            return keywords
        case .failure(let message):
            keywordState = .failed(message: message)
            return nil
        }
    }

    func runResumeReview(
        for application: ApplicationRecord,
        resume: ResumeVersion,
        persona: Persona,
        using aiWorkspace: AIWorkspace
    ) async -> GroundedReview? {
        withAnimation { reviewState = .running(message: "Analyzing resume fit…") }
        defer { if reviewState.isRunning { reviewState = .idle } }
        let review = await aiWorkspace.performGroundedReview(for: application, resume: resume, persona: persona)
        if let review {
            withAnimation { reviewState = .idle }
        } else {
            withAnimation { reviewState = .failed(message: "Review failed. Ensure Ollama is running and the resume is distilled.") }
        }
        return review
    }

    func generateCoverLetter(
        for application: ApplicationRecord,
        persona: Persona,
        template: WorkflowTemplate?,
        using aiWorkspace: AIWorkspace
    ) async -> CoverLetterDraft? {
        coverLetterState = .running(message: "Generating draft…")
        guard let draft = await aiWorkspace.draftCoverLetter(for: application, persona: persona, template: template) else {
            coverLetterState = .failed(message: "RoleForge could not generate a draft. Your existing draft and saved versions were left unchanged.")
            return nil
        }
        coverLetterState = .succeeded(message: "Draft generated.")
        return draft
    }

    func searchBullets(query: String, persona: Persona, using aiWorkspace: AIWorkspace) async -> [AIWorkspace.BulletMatch] {
        bulletSearchState = .running(message: "Scoring bullets…")
        let matches = await aiWorkspace.semanticBulletMatches(for: query, persona: persona)
        bulletSearchState = matches.isEmpty ? .idle : .succeeded(message: "\(matches.count) match\(matches.count == 1 ? "" : "es") found.")
        return matches
    }

    func resetBulletSearch() {
        bulletMatches = []
        bulletSearchQuery = ""
    }

    func exportCoverLetter(body: String, company: String, title: String) -> String {
        let safeCompany = company.isEmpty ? "company" : company.replacingOccurrences(of: " ", with: "-")
        let safeTitle = title.isEmpty ? "role" : title.replacingOccurrences(of: " ", with: "-")
        let fileName = "\(safeCompany)-\(safeTitle)-cover-letter.txt".lowercased()
        if let url = AppPersistence.exportCoverLetter(body: body, suggestedFileName: fileName) {
            return "Exported to \(url.lastPathComponent)."
        }
        return "Export cancelled."
    }
}
