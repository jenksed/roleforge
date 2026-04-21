import Testing
@testable import RoleForgeCore

@Test func modelBackendTitlesRemainStable() {
    #expect(ModelBackend.disabled.title == "Disabled")
    #expect(ModelBackend.ollamaLocal.title == "Ollama Local")
    #expect(ModelBackend.llamaCppLocal.title == "llama.cpp Local")
    #expect(ModelBackend.disabled.availabilityLabel == "Unavailable")
    #expect(ModelBackend.ollamaLocal.availabilityLabel == "Available")
}

private struct StubAIClient: AIClient {
    enum StubError: Error {
        case offline
    }

    let backend: ModelBackend
    let keywordResult: Result<[String], Error>

    func summarize(jobDescription: String) async throws -> String {
        ""
    }

    func extractKeywords(from jobDescription: String) async throws -> [String] {
        try keywordResult.get()
    }

    func suggestPersonaFit(for jobDescription: String, personas: [Persona]) async throws -> PersonaFitSuggestion? {
        nil
    }

    func draftCoverLetter(for request: CoverLetterDraftRequest) async throws -> CoverLetterDraft {
        CoverLetterDraft(body: "", rationale: "")
    }

    func performGroundedReview(jobDescription: String, structuredProfile: ResumeVersion.StructuredProfile) async throws -> GroundedReview? {
        nil
    }

    func suggestHonestAlignment(roleTitle: String, resumeText: String) async throws -> String? {
        nil
    }
}

private final class CapturingAIClient: AIClient, @unchecked Sendable {
    let backend: ModelBackend = .ollamaLocal
    private(set) var capturedRequest: CoverLetterDraftRequest?

    func summarize(jobDescription: String) async throws -> String { "" }
    func extractKeywords(from jobDescription: String) async throws -> [String] { [] }
    func suggestPersonaFit(for jobDescription: String, personas: [Persona]) async throws -> PersonaFitSuggestion? { nil }

    func draftCoverLetter(for request: CoverLetterDraftRequest) async throws -> CoverLetterDraft {
        capturedRequest = request
        return CoverLetterDraft(body: "Draft body. [Bullet #1].", rationale: "Evidence from persona.")
    }

    func performGroundedReview(jobDescription: String, structuredProfile: ResumeVersion.StructuredProfile) async throws -> GroundedReview? {
        nil
    }

    func suggestHonestAlignment(roleTitle: String, resumeText: String) async throws -> String? {
        nil
    }
}

private enum RoleForgeTestError: Error {
    case missingSnapshot
}

@Test func keywordExtractionFeedbackReportsBackendUnavailable() async {
    let workspace = await AIWorkspace(
        client: StubAIClient(
            backend: .disabled,
            keywordResult: .success(["swift"])
        )
    )

    let result = await workspace.extractKeywordsWithFeedback(from: "Build resilient Swift apps.")

    #expect(
        result == .failure("Keyword extraction requires an active local AI backend. Enable Ollama Local to continue.")
    )
}

@Test func keywordExtractionFeedbackReportsSuccessfulExtraction() async {
    let workspace = await AIWorkspace(
        client: StubAIClient(
            backend: .ollamaLocal,
            keywordResult: .success(["swift", "resilience"])
        )
    )

    let result = await workspace.extractKeywordsWithFeedback(from: "Build resilient Swift apps.")

    #expect(result == .success(["swift", "resilience"]))
}

@Test func keywordExtractionFeedbackReportsClientFailure() async {
    let workspace = await AIWorkspace(
        client: StubAIClient(
            backend: .ollamaLocal,
            keywordResult: .failure(StubAIClient.StubError.offline)
        )
    )

    let result = await workspace.extractKeywordsWithFeedback(from: "Build resilient Swift apps.")

    #expect(
        result == .failure("Keyword extraction failed with the current backend. Verify the local model runtime is available and try again.")
    )
}

@MainActor
@Test func appStoreStartsEmptyWithoutPersistedSnapshot() {
    let store = AppStore(loadPersistedSnapshot: false)

    #expect(store.personas.isEmpty)
    #expect(store.applications.isEmpty)
    #expect(store.templates.isEmpty)
}

@Test func jobImportProviderDetectionRecognizesSupportedSources() {
    #expect(
        JobImportProviderDetector.detect(host: "www.linkedin.com", path: "/jobs/view/123456") == .linkedin
    )
    #expect(
        JobImportProviderDetector.detect(host: "www.indeed.com", path: "/viewjob") == .indeed
    )
    #expect(
        JobImportProviderDetector.detect(host: "boards.greenhouse.io", path: "/acme/jobs/12345") == .greenhouse
    )
}

@Test func jobImportProviderDetectionRejectsUnsupportedSources() {
    #expect(
        JobImportProviderDetector.detect(host: "example.com", path: "/jobs/123") == nil
    )
}

@Test func greenhouseParserExtractsNormalizedPosting() throws {
    let html = """
    <html>
      <head>
        <meta property="og:title" content="Senior Product Manager at Acme Health">
        <title>Senior Product Manager at Acme Health</title>
      </head>
      <body>
        <div class="opening">
          <a class="company-name">Acme Health</a>
          <div class="location">Detroit, MI</div>
        </div>
        <div class="content">
          <p>Lead roadmap definition for clinician workflow products.</p>
          <ul>
            <li>Partner with design and engineering.</li>
            <li>Drive experimentation and metrics.</li>
          </ul>
        </div>
      </body>
    </html>
    """

    let posting = try GreenhouseJobParser().parse(
        html: html,
        urlString: "https://boards.greenhouse.io/acme/jobs/12345"
    )

    #expect(posting.source == ImportedJobPosting.Source.greenhouse)
    #expect(posting.title == "Senior Product Manager")
    #expect(posting.company == "Acme Health")
    #expect(posting.location == "Detroit, MI")
    #expect(posting.cleanedDescription.contains("Lead roadmap definition"))
    #expect(posting.cleanedDescription.contains("• Partner with design and engineering."))
}

@Test func greenhouseParserRejectsEmptyDescription() {
    let html = """
    <html>
      <head>
        <meta property="og:title" content="Program Manager at Acme Ops">
      </head>
      <body>
        <div class="location">Remote</div>
      </body>
    </html>
    """

    #expect(throws: JobImportError.self) {
        try GreenhouseJobParser().parse(
            html: html,
            urlString: "https://boards.greenhouse.io/acme/jobs/999"
        )
    }
}

@Test func indeedParserExtractsNormalizedPosting() throws {
    let html = """
    <html>
      <head>
        <title>Technology Systems Specialist - Independence, OH 44131 - Indeed.com</title>
      </head>
      <body>
        <main>
          <h1>Technology Systems Specialist</h1>
          <div>Sixth City Glazing</div>
          <div>4605 Spring Rd, Independence, OH 44131</div>
          <div>Hybrid work</div>
          <h2>Full job description</h2>
          <p>Technology Systems Specialist</p>
          <p>Cleveland, OH | Full-Time | $65,000-$73,000</p>
          <p>About the Company</p>
          <p>We're a growing commercial glazing contractor based in Cleveland.</p>
          <ul>
            <li>Learn and master Monday.com to make it the operating system for our entire company</li>
            <li>Build workflow automations that eliminate manual busywork</li>
          </ul>
          <p>If you require alternative methods of application or screening, you must approach the employer directly.</p>
        </main>
      </body>
    </html>
    """

    let posting = try IndeedJobParser().parse(
        html: html,
        urlString: "https://www.indeed.com/viewjob?jk=63e343eceb48d805"
    )

    #expect(posting.source == ImportedJobPosting.Source.indeed)
    #expect(posting.title == "Technology Systems Specialist")
    #expect(posting.company == "Sixth City Glazing")
    #expect(posting.cleanedDescription.contains("We're a growing commercial glazing contractor"))
    #expect(posting.cleanedDescription.contains("• Learn and master Monday.com"))
}

@Test func linkedInParserExtractsNormalizedPostingFromStructuredData() throws {
    let html = """
    <html>
      <head>
        <title>Staff Product Manager | LinkedIn</title>
        <meta property="og:title" content="Staff Product Manager | LinkedIn">
        <script type="application/ld+json">
        {
          "title": "Staff Product Manager",
          "description": "<p>Lead platform strategy across hiring workflow products.</p><ul><li>Partner with design and engineering</li><li>Define measurable roadmap outcomes</li></ul>",
          "hiringOrganization": { "name": "Northstar Health" },
          "jobLocation": {
            "address": {
              "addressLocality": "Detroit",
              "addressRegion": "MI"
            }
          }
        }
        </script>
      </head>
      <body>
        <div class="topcard__flavor-row">Northstar Health</div>
        <div class="show-more-less-html__markup">
          <p>Lead platform strategy across hiring workflow products.</p>
          <ul>
            <li>Partner with design and engineering</li>
            <li>Define measurable roadmap outcomes</li>
          </ul>
        </div>
      </body>
    </html>
    """

    let posting = try LinkedInJobParser().parse(
        html: html,
        urlString: "https://www.linkedin.com/jobs/view/1234567890/"
    )

    #expect(posting.source == .linkedin)
    #expect(posting.title == "Staff Product Manager")
    #expect(posting.company == "Northstar Health")
    #expect(posting.location == "Detroit, MI")
    #expect(posting.cleanedDescription.contains("Lead platform strategy across hiring workflow products."))
    #expect(posting.cleanedDescription.contains("• Partner with design and engineering"))
}

@Test func linkedInParserFlagsWeakDescriptionsForReview() throws {
    let html = """
    <html>
      <head>
        <title>Product Operations Lead | LinkedIn</title>
      </head>
      <body>
        <div class="top-card-layout__title">Product Operations Lead</div>
        <div class="topcard__org-name-link">Northstar Health</div>
        <div class="show-more-less-html__markup">
          <p>Lead onboarding workflows.</p>
        </div>
      </body>
    </html>
    """

    let posting = try LinkedInJobParser().parse(
        html: html,
        urlString: "https://www.linkedin.com/jobs/view/555555/"
    )

    #expect(posting.assessment.descriptionConfidence == .needsReview)
    #expect(posting.assessment.isWeakImport)
}

@Test func importFailureStateExplainsUnsupportedSourcesAndPreservesManualFallback() {
    let failure = JobImportFailureState.jobImport(
        .unsupportedURL,
        mode: .createNew,
        provider: nil
    )

    #expect(failure.sectionTitle == "Unsupported Source")
    #expect(failure.preservesURL)
    #expect(failure.manualActionTitle == "Create Manual Draft With Preserved Link")
    #expect(failure.recoveryGuidance.contains("Greenhouse, Indeed, and LinkedIn"))
}

@MainActor
@Test func importFailureStateExplainsBlockedProviderFailures() {
    let failure = JobImportFailureState.jobImport(
        .blockedBySite(.linkedin),
        mode: .updateExisting(applicationID: SampleData.productPersonaID),
        provider: .linkedin
    )

    #expect(failure.sectionTitle == "LinkedIn Import Blocked")
    #expect(failure.message.contains("blocked extraction"))
    #expect(failure.preservesURL)
    #expect(failure.manualActionTitle == "Preserve Link On Current Application")
}

@Test func importFailureStateKeepsProviderContextForGenericFailures() {
    let failure = JobImportFailureState.generic(
        mode: .createNew,
        provider: .indeed
    )

    #expect(failure.message == "RoleForge could not import this job posting.")
    #expect(failure.recoveryGuidance.contains("Indeed"))
    #expect(failure.preservesURL)
}

@MainActor
@Test func templateImpactAssignsPersonaAndAppendsNotesWithoutOverwriting() {
    let personaID = SampleData.productPersonaID
    let template = WorkflowTemplate(
        kind: .coverLetter,
        name: "Product Narrative",
        summary: "Lead with product strategy.",
        defaults: TemplateDefaults(
            defaultPersonaID: personaID,
            coverLetterTone: "Direct",
            notes: "Call out roadmap and experimentation evidence."
        )
    )
    let application = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        notes: "Existing recruiter note.",
        status: .drafting
    )

    let impact = template.impact(on: application)
    #expect(impact.assignsDefaultPersona)
    #expect(impact.appendsNotes)
    #expect(impact.preservesExistingNotes)

    let updated = template.applyingDefaults(to: application)
    #expect(updated.personaID == personaID)
    #expect(updated.notes.contains("Existing recruiter note."))
    #expect(updated.notes.contains("Lead with product strategy."))
    #expect(updated.notes.contains("Call out roadmap and experimentation evidence."))
}

@MainActor
@Test func templateImpactSkipsDuplicateGuidanceAndDoesNotChangeExistingPersona() {
    let personaID = SampleData.productPersonaID
    let guidance = "Use concrete product evidence."
    let template = WorkflowTemplate(
        kind: .coverLetter,
        name: "Product Narrative",
        summary: guidance,
        defaults: TemplateDefaults(
            defaultPersonaID: SampleData.opsPersonaID,
            notes: ""
        )
    )
    let application = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        notes: "Existing recruiter note.\n\n\(guidance)",
        status: .drafting,
        personaID: personaID
    )

    let impact = template.impact(on: application)
    #expect(impact.assignsDefaultPersona == false)
    #expect(impact.appendsNotes == false)

    let updated = template.applyingDefaults(to: application)
    #expect(updated.personaID == personaID)
    #expect(updated.notes == application.notes)
}

@Test func importedJobAssessmentFlagsWeakDescriptions() {
    let weakPosting = ImportedJobPosting(
        source: .greenhouse,
        sourceURLString: "https://boards.greenhouse.io/acme/jobs/1",
        company: "Acme",
        title: "Senior PM",
        cleanedDescription: "Own roadmap and partner with engineering."
    )
    let strongPosting = ImportedJobPosting(
        source: .greenhouse,
        sourceURLString: "https://boards.greenhouse.io/acme/jobs/2",
        company: "Acme",
        title: "Senior PM",
        cleanedDescription: String(repeating: "Lead product strategy and cross-functional execution. ", count: 20)
    )

    #expect(weakPosting.assessment.descriptionConfidence == ImportedFieldConfidence.needsReview)
    #expect(weakPosting.assessment.isWeakImport)
    #expect(strongPosting.assessment.descriptionConfidence == ImportedFieldConfidence.confirmed)
    #expect(strongPosting.assessment.isWeakImport == false)
}

@MainActor
@Test func duplicateDetectionMatchesExactLinkAndCompanyTitlePairs() {
    let existing = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        link: "https://boards.greenhouse.io/acme/jobs/12345",
        status: .prospect
    )
    let second = ApplicationRecord(
        company: "Northstar",
        title: "Program Manager",
        link: "https://example.com/jobs/1",
        status: .drafting
    )
    let store = AppStore(
        personas: [],
        applications: [existing, second],
        templates: [],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    let linkMatch = ImportedJobPosting(
        source: .greenhouse,
        sourceURLString: "https://boards.greenhouse.io/acme/jobs/12345?gh_jid=12345",
        company: "Different Co",
        title: "Different Title",
        cleanedDescription: "Imported description"
    )
    let titleCompanyMatch = ImportedJobPosting(
        source: .indeed,
        sourceURLString: "https://www.indeed.com/viewjob?jk=xyz",
        company: "Acme",
        title: "Senior PM",
        cleanedDescription: "Imported description"
    )

    #expect(store.duplicateApplications(for: linkMatch).map(\.id) == [existing.id])
    #expect(store.duplicateApplications(for: titleCompanyMatch).map(\.id) == [existing.id])
    #expect(store.duplicateApplications(for: titleCompanyMatch, excluding: existing.id).isEmpty)
}

@Test func exportingCoverLetterWritesExternalFileWithoutMutatingApplicationRecord() throws {
    let application = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        jobDescription: "Lead roadmap definition.",
        notes: "Recruiter intro on Tuesday.",
        status: .drafting,
        extractedKeywords: ["roadmap", "product"],
        coverLetterDraft: "Dear Acme team,\nI build durable products.",
        coverLetterRationale: "Grounded in roadmap and delivery evidence.",
        coverLetterVersions: [
            .init(body: "Older draft", rationale: "Previous pass")
        ]
    )
    let originalApplication = application

    let exportedBody = try AppPersistence.exportedCoverLetterBodyForTesting(
        application.coverLetterDraft,
        suggestedFileName: "acme-cover-letter.txt"
    )

    #expect(exportedBody == application.coverLetterDraft)
    #expect(application == originalApplication)
}

@Test func applicationTimelineCapturesKeyStatusTransitions() {
    var application = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        status: ApplicationStatus.prospect
    )
    let createdAt = application.timeline.createdAt

    application.updateStatus(ApplicationStatus.applied)
    #expect(application.timeline.createdAt == createdAt)
    #expect(application.timeline.appliedAt != nil)

    let appliedAt = application.timeline.appliedAt
    application.updateStatus(ApplicationStatus.interview)
    #expect(application.timeline.appliedAt == appliedAt)
    #expect(application.timeline.interviewAt != nil)

    application.updateStatus(ApplicationStatus.closed)
    #expect(application.timeline.closedAt != nil)
}

@Test func snapshotRoundTripPreservesTemplatesApplicationsAndTimelineMetadata() throws {
    let persona = Persona(
        name: "Product Operator",
        headline: "Lead PM",
        summary: "Builds durable workflow software.",
        keywords: ["product", "systems"],
        targetIndustries: ["SaaS"],
        targetSeniority: "Senior"
    )
    let template = WorkflowTemplate(
        kind: .coverLetter,
        name: "Product Narrative",
        summary: "Lead with execution depth.",
        personaID: persona.id,
        instructionText: "Use concrete launch evidence."
    )
    let application = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        link: "https://example.com/jobs/123",
        jobDescription: "Lead roadmap execution and cross-functional delivery.",
        notes: "Recruiter screen complete.",
        status: .prospect,
        personaID: persona.id,
        appliedTemplateID: template.id,
        extractedKeywords: ["roadmap", "delivery"],
        coverLetterDraft: "Dear Acme team,",
        coverLetterRationale: "Grounded in launch and execution evidence.",
        coverLetterVersions: [
            .init(
                body: "Saved draft body",
                rationale: "Earlier rationale"
            )
        ],
        attachments: [
            .init(
                originalFileName: "acme-resume.pdf",
                storedFileName: "stored-resume.pdf"
            )
        ]
    )
    var persistedApplication = application
    persistedApplication.updateStatus(.applied)
    persistedApplication.updateStatus(.interview)

    let loadedSnapshot = try AppPersistence.withTemporaryTestingBaseURL { _ in
        AppPersistence.saveSnapshot(
            personas: [persona],
            applications: [persistedApplication],
            templates: [template]
        )

        guard let snapshot = AppPersistence.loadSnapshot() else {
            throw RoleForgeTestError.missingSnapshot
        }

        return snapshot
    }

    let loadedApplication = try #require(loadedSnapshot.applications.first)

    #expect(loadedSnapshot.personas == [persona])
    #expect(loadedSnapshot.templates == [template])
    #expect(loadedApplication.company == persistedApplication.company)
    #expect(loadedApplication.title == persistedApplication.title)
    #expect(loadedApplication.personaID == persona.id)
    #expect(loadedApplication.appliedTemplateID == template.id)
    #expect(loadedApplication.coverLetterVersions.count == 1)
    #expect(loadedApplication.attachments.count == 1)
    #expect(loadedApplication.timeline.appliedAt != nil)
    #expect(loadedApplication.timeline.interviewAt != nil)
}

@MainActor
@Test func applicationAttachmentImportPersistsAcrossReloadAndDeletesStoredFile() throws {
    let sourceContents = "Tailored resume and recruiter notes."

    try AppPersistence.withTemporaryTestingBaseURL { _ in
        try AppPersistence.withTemporaryTestingFile(named: "packet.txt", contents: sourceContents) { sourceURL in
            let application = ApplicationRecord(
                company: "Acme",
                title: "Senior PM",
                status: .drafting
            )
            let store = AppStore(
                personas: [],
                applications: [application],
                templates: [],
                aiWorkspace: AIWorkspace(),
                loadPersistedSnapshot: false
            )

            try store.importAttachment(from: sourceURL, for: application.id)
            let importedAttachment = try #require(store.applications.first?.attachments.first)
            let importedURL = try #require(
                AppPersistence.attachmentFileURL(for: importedAttachment, applicationID: application.id)
            )

            #expect(try AppPersistence.fileContentsForTesting(at: importedURL) == sourceContents)

            let reloadedStore = AppStore(aiWorkspace: AIWorkspace(), loadPersistedSnapshot: true)
            let reloadedAttachment = try #require(reloadedStore.applications.first?.attachments.first)
            let reloadedURL = try #require(
                AppPersistence.attachmentFileURL(for: reloadedAttachment, applicationID: application.id)
            )

            #expect(reloadedAttachment.originalFileName == "packet.txt")
            #expect(try AppPersistence.fileContentsForTesting(at: reloadedURL) == sourceContents)

            reloadedStore.deleteAttachment(reloadedAttachment.id, for: application.id)

            #expect(reloadedStore.applications.first?.attachments.isEmpty == true)
            #expect(AppPersistence.attachmentFileURL(for: reloadedAttachment, applicationID: application.id) == nil)
        }
    }
}

@MainActor
@Test func personaArchiveRestoreDeleteAndResumeImportBehaveSafely() throws {
    let sourceContents = "Lead product strategy across workflow software."

    try AppPersistence.withTemporaryTestingBaseURL { _ in
        try AppPersistence.withTemporaryTestingFile(named: "resume.txt", contents: sourceContents) { sourceURL in
            let persona = Persona(
                name: "Product Operator",
                headline: "Senior PM",
                summary: "Builds durable systems."
            )
            let linkedApplication = ApplicationRecord(
                company: "Acme",
                title: "Senior PM",
                status: .prospect,
                personaID: persona.id
            )
            let store = AppStore(
                personas: [persona],
                applications: [linkedApplication],
                templates: [],
                aiWorkspace: AIWorkspace(),
                loadPersistedSnapshot: false
            )

            store.selectedPersonaID = persona.id
            store.archiveSelectedPersona()
            #expect(store.personas.first?.isArchived == true)

            store.restoreSelectedPersona()
            #expect(store.personas.first?.isArchived == false)

            try store.importResume(from: sourceURL, for: persona.id, as: .txt)
            let importedResume = try #require(store.personas.first?.resumeVersions.first)
            let importedResumeURL = try #require(
                AppPersistence.resumeFileURL(for: importedResume, personaID: persona.id)
            )

            #expect(try AppPersistence.fileContentsForTesting(at: importedResumeURL) == sourceContents)
            #expect(AppPersistence.extractedResumeText(for: importedResume, personaID: persona.id) == sourceContents)

            store.deleteSelectedPersona()

            #expect(store.personas.isEmpty)
            #expect(store.applications.first?.personaID == nil)
            #expect(AppPersistence.resumeFileURL(for: importedResume, personaID: persona.id) == nil)
        }
    }
}

@MainActor
@Test func resumeImportKeepsStoredFileWhenExtractionFails() throws {
    try AppPersistence.withTemporaryTestingBaseURL { _ in
        try AppPersistence.withTemporaryTestingFile(named: "resume.txt", contents: "  \n  ") { sourceURL in
            let persona = Persona(
                name: "Operations Lead",
                headline: "Program Manager",
                summary: ""
            )
            let store = AppStore(
                personas: [persona],
                applications: [],
                templates: [],
                aiWorkspace: AIWorkspace(),
                loadPersistedSnapshot: false
            )

            try store.importResume(from: sourceURL, for: persona.id, as: .txt)

            let importedResume = try #require(store.personas.first?.resumeVersions.first)
            let importedResumeURL = try #require(
                AppPersistence.resumeFileURL(for: importedResume, personaID: persona.id)
            )

            #expect(importedResume.originalFileName == "resume.txt")
            #expect(AppPersistence.extractedResumeText(for: importedResume, personaID: persona.id) == nil)
            #expect(try AppPersistence.fileContentsForTesting(at: importedResumeURL) == "  \n  ")
        }
    }
}

@MainActor
@Test func applicationArchiveRestoreDeleteAndImportRefreshPersistAcrossReload() throws {
    let sourceContents = "Tailored resume packet."

    try AppPersistence.withTemporaryTestingBaseURL { _ in
        try AppPersistence.withTemporaryTestingFile(named: "packet.txt", contents: sourceContents) { sourceURL in
            let application = ApplicationRecord(
                company: "Placeholder Co",
                title: "Placeholder Role",
                link: "https://example.com/original",
                jobDescription: "Original description",
                status: .prospect
            )
            let store = AppStore(
                personas: [],
                applications: [application],
                templates: [],
                aiWorkspace: AIWorkspace(),
                loadPersistedSnapshot: false
            )

            store.selectedApplicationID = application.id
            store.archiveSelectedApplication()
            #expect(store.applications.first?.isArchived == true)

            store.restoreSelectedApplication()
            #expect(store.applications.first?.isArchived == false)

            let posting = ImportedJobPosting(
                source: .greenhouse,
                sourceURLString: "https://boards.greenhouse.io/acme/jobs/12345",
                company: "Acme",
                title: "Senior PM",
                cleanedDescription: "Lead roadmap execution and delivery quality."
            )
            store.updateApplication(
                id: application.id,
                from: posting,
                replacing: ImportedFieldSet(
                    title: true,
                    company: true,
                    link: true,
                    jobDescription: true
                )
            )
            try store.importAttachment(from: sourceURL, for: application.id)

            let reloadedStore = AppStore(aiWorkspace: AIWorkspace(), loadPersistedSnapshot: true)
            let reloadedApplication = try #require(reloadedStore.applications.first)
            let importedAttachment = try #require(reloadedApplication.attachments.first)
            let importedAttachmentURL = try #require(
                AppPersistence.attachmentFileURL(for: importedAttachment, applicationID: application.id)
            )

            #expect(reloadedApplication.company == "Acme")
            #expect(reloadedApplication.title == "Senior PM")
            #expect(reloadedApplication.link == posting.sourceURL.absoluteString)
            #expect(reloadedApplication.jobDescription == posting.cleanedDescription)
            #expect(reloadedApplication.isArchived == false)
            #expect(try AppPersistence.fileContentsForTesting(at: importedAttachmentURL) == sourceContents)

            reloadedStore.selectedApplicationID = application.id
            reloadedStore.deleteSelectedApplication()

            #expect(reloadedStore.applications.isEmpty)
            #expect(AppPersistence.attachmentFileURL(for: importedAttachment, applicationID: application.id) == nil)
        }
    }
}

@MainActor
@Test func templateDuplicationAndDeletionBehaveSafely() {
    let personaID = SampleData.productPersonaID
    let template = WorkflowTemplate(
        kind: .coverLetter,
        name: "Original Template",
        summary: "Original Summary",
        personaID: personaID,
        instructionText: "Original Instructions"
    )
    let store = AppStore(
        personas: [],
        applications: [],
        templates: [template],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    store.selectedTemplateID = template.id
    store.duplicateSelectedTemplate()

    #expect(store.templates.count == 2)
    let duplicate = try! #require(store.templates.first(where: { $0.id != template.id }))
    #expect(duplicate.name == "Original Template Copy")
    #expect(duplicate.personaID == personaID)
    #expect(duplicate.instructionText == "Original Instructions")
    #expect(store.selectedTemplateID == duplicate.id)

    store.deleteSelectedTemplate()
    #expect(store.templates.count == 1)
    #expect(store.templates.first?.id == template.id)
    #expect(store.selectedTemplateID == template.id)

    store.deleteSelectedTemplate()
    #expect(store.templates.isEmpty)
    #expect(store.selectedTemplateID == nil)
}

// MARK: - V3 Migration Tests

@Test func personaV3FieldsDecodeGracefullyFromPreV3Snapshot() throws {
    // Writes a pre-V3 snapshot JSON (no V3 fields) and verifies it loads with safe defaults
    let preV3SnapshotJSON = """
    {
      "applications": [],
      "personas": [
        {
          "id": "A1B2C3D4-E5F6-7890-ABCD-EF1234567890",
          "name": "Product Lead",
          "headline": "Senior PM",
          "summary": "Builds durable workflow software.",
          "keywords": ["product", "roadmap"],
          "targetIndustries": ["SaaS"],
          "targetSeniority": "Senior",
          "isArchived": false,
          "bullets": [],
          "resumeVersions": []
        }
      ],
      "templates": []
    }
    """

    let snapshot = try AppPersistence.withTemporaryTestingBaseURL { _ in
        try AppPersistence.writeRawSnapshotForTesting(preV3SnapshotJSON)
        guard let loaded = AppPersistence.loadSnapshot() else {
            throw RoleForgeTestError.missingSnapshot
        }
        return loaded
    }

    let persona = try #require(snapshot.personas.first)
    #expect(persona.name == "Product Lead")
    #expect(persona.targetSeniority == "Senior")
    #expect(persona.valueProposition == "")
    #expect(persona.coreNarrative == "")
    #expect(persona.tonePreferences == "")
    #expect(persona.hasSeenPositioningNudge == false)
}

@Test func snapshotRoundTripPreservesV3PersonaPositioningFields() throws {
    let persona = Persona(
        name: "Engineering Manager",
        headline: "EM, Platform",
        summary: "Leads platform infrastructure teams.",
        keywords: ["systems", "leadership"],
        targetSeniority: "Staff",
        valueProposition: "I turn ambiguous platform problems into durable systems.",
        coreNarrative: "Ten years building resilient infrastructure.",
        tonePreferences: "Technical and direct",
        hasSeenPositioningNudge: true
    )

    let loadedSnapshot = try AppPersistence.withTemporaryTestingBaseURL { _ in
        AppPersistence.saveSnapshot(
            personas: [persona],
            applications: [],
            templates: []
        )
        guard let snapshot = AppPersistence.loadSnapshot() else {
            throw RoleForgeTestError.missingSnapshot
        }
        return snapshot
    }

    let loaded = try #require(loadedSnapshot.personas.first)
    #expect(loaded.valueProposition == persona.valueProposition)
    #expect(loaded.coreNarrative == persona.coreNarrative)
    #expect(loaded.tonePreferences == persona.tonePreferences)
    #expect(loaded.hasSeenPositioningNudge == true)
}

// MARK: - V3 Lane Switching Tests

@MainActor
@Test func laneFilterShowsOnlyApplicationsForActiveLane() {
    let personaA = Persona(name: "Product", headline: "PM", summary: "")
    let personaB = Persona(name: "EM", headline: "Engineering Manager", summary: "")
    let appA1 = ApplicationRecord(company: "Acme", title: "PM Role", status: .prospect, personaID: personaA.id)
    let appA2 = ApplicationRecord(company: "Beta", title: "Senior PM", status: .applied, personaID: personaA.id)
    let appB1 = ApplicationRecord(company: "Corp", title: "EM Role", status: .prospect, personaID: personaB.id)
    let unassigned = ApplicationRecord(company: "Startup", title: "TBD", status: .prospect, personaID: nil)

    let store = AppStore(
        personas: [personaA, personaB],
        applications: [appA1, appA2, appB1, unassigned],
        templates: [],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    store.activeLanePersonaID = personaA.id
    let laneAIDs = Set(store.filteredApplications.map(\.id))
    #expect(laneAIDs == Set([appA1.id, appA2.id]))

    store.activeLanePersonaID = personaB.id
    let laneBResults = store.filteredApplications
    #expect(laneBResults.map(\.id) == [appB1.id])

    store.activeLanePersonaID = nil
    #expect(store.filteredApplications.count == 4)
}

@MainActor
@Test func newApplicationInheritsActiveLanePersonaID() {
    let persona = Persona(name: "Product", headline: "PM", summary: "")
    let store = AppStore(
        personas: [persona],
        applications: [],
        templates: [],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    store.activeLanePersonaID = persona.id
    store.addApplication()

    let created = try! #require(store.applications.first)
    #expect(created.personaID == persona.id)
}

// MARK: - V3 Scoped Template Tests

@MainActor
@Test func templatesForApplicationReturnsUnscopedAndMatchingPersonaTemplates() {
    let personaA = Persona(name: "Product", headline: "PM", summary: "")
    let personaB = Persona(name: "EM", headline: "Engineering Manager", summary: "")
    let global = WorkflowTemplate(kind: .coverLetter, name: "Global", summary: "", personaID: nil)
    let scopedA = WorkflowTemplate(kind: .coverLetter, name: "Product Narrative", summary: "", personaID: personaA.id)
    let scopedB = WorkflowTemplate(kind: .coverLetter, name: "EM Narrative", summary: "", personaID: personaB.id)

    let store = AppStore(
        personas: [personaA, personaB],
        applications: [],
        templates: [global, scopedA, scopedB],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    let forPersonaA = store.templatesForApplication(personaID: personaA.id)
    #expect(Set(forPersonaA.map(\.id)) == Set([global.id, scopedA.id]))

    let forPersonaB = store.templatesForApplication(personaID: personaB.id)
    #expect(Set(forPersonaB.map(\.id)) == Set([global.id, scopedB.id]))

    let forUnassigned = store.templatesForApplication(personaID: nil)
    #expect(forUnassigned.map(\.id) == [global.id])
}

@MainActor
@Test func scopingTemplateToADifferentPersonaDoesNotMutateExistingApplicationRecord() {
    let personaA = Persona(name: "Product", headline: "PM", summary: "")
    let personaB = Persona(name: "EM", headline: "Engineering Manager", summary: "")
    var template = WorkflowTemplate(kind: .coverLetter, name: "Shared Template", summary: "", personaID: nil)
    let application = ApplicationRecord(
        company: "Acme",
        title: "Senior PM",
        status: .drafting,
        personaID: personaA.id,
        appliedTemplateID: template.id
    )
    let store = AppStore(
        personas: [personaA, personaB],
        applications: [application],
        templates: [template],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    template.personaID = personaB.id
    store.templates[0] = template

    let storedApplication = try! #require(store.applications.first)
    #expect(storedApplication.appliedTemplateID == template.id)
    #expect(storedApplication.personaID == personaA.id)
}

@MainActor
@Test func newApplicationWithNoActiveLaneFallsBackToSelectedPersona() {
    let persona = Persona(name: "Product", headline: "PM", summary: "")
    let store = AppStore(
        personas: [persona],
        applications: [],
        templates: [],
        aiWorkspace: AIWorkspace(),
        loadPersistedSnapshot: false
    )

    store.selectedPersonaID = persona.id
    store.activeLanePersonaID = nil
    store.addApplication()

    let created = try! #require(store.applications.first)
    #expect(created.personaID == persona.id)
}

// MARK: - V3 Lane Gap Analysis Tests

@Test func keywordGapAnalyzerIdentifiesCoveredAndMissingKeywords() {
    let bullets = [
        AchievementBullet(text: "Led cross-functional product roadmap and delivery execution for three product lines."),
        AchievementBullet(text: "Drove stakeholder alignment and experimentation across engineering and design teams.")
    ]

    let keywords = ["roadmap", "experimentation", "leadership", "kubernetes"]
    let report = KeywordGapAnalyzer.analyze(keywords: keywords, bullets: bullets)

    #expect(report.covered.contains("roadmap"))
    #expect(report.covered.contains("experimentation"))
    #expect(report.missing.contains("kubernetes"))
    #expect(report.coveredCount == 3)
    #expect(report.missingCount == 1)
}

@Test func keywordGapAnalyzerReturnsAllMissingWhenBulletsAreEmpty() {
    let report = KeywordGapAnalyzer.analyze(
        keywords: ["product", "strategy", "roadmap"],
        bullets: []
    )
    #expect(report.coveredCount == 0)
    #expect(Set(report.missing) == Set(["product", "strategy", "roadmap"]))
}

// MARK: - V3 AI Prompt Snapshot Tests

@MainActor
@Test func personaValuePropAndToneReachCoverLetterDraftRequest() async {
    let capturingClient = CapturingAIClient()
    let workspace = await AIWorkspace(client: capturingClient)
    let persona = Persona(
        name: "Engineering Manager",
        headline: "EM, Platform",
        summary: "Leads resilient infrastructure teams.",
        keywords: ["systems", "leadership"],
        valueProposition: "I turn ambiguous platform problems into durable systems.",
        tonePreferences: "Technical and direct"
    )
    let application = ApplicationRecord(
        company: "Acme",
        title: "EM, Platform",
        jobDescription: "Lead the platform engineering team.",
        status: .drafting,
        personaID: persona.id
    )

    _ = await workspace.draftCoverLetter(for: application, persona: persona)

    let captured = try! #require(capturingClient.capturedRequest)
    #expect(captured.personaValueProposition == "I turn ambiguous platform problems into durable systems.")
    #expect(captured.personaTonePreferences == "Technical and direct")
}
