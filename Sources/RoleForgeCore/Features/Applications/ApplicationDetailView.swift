import SwiftUI

struct ApplicationDetailView: View {
    @State private var viewModel = ApplicationDetailViewModel()
    @Binding var application: ApplicationRecord
    let personas: [Persona]
    let templates: [WorkflowTemplate]
    @Bindable var aiWorkspace: AIWorkspace
    let importer: any JobImportClient
    let duplicateMatches: (ImportedJobPosting, UUID?) -> [ApplicationRecord]
    let updateFromImport: (UUID, ImportedJobPosting, ImportedFieldSet) -> Void
    let importAttachment: (URL, UUID) throws -> Void
    let deleteAttachment: (UUID, UUID) -> Void
    let archiveApplication: () -> Void
    let restoreApplication: () -> Void
    let deleteApplication: () -> Void
    let navigateToPersona: ((UUID) -> Void)?

    var body: some View {
        Form {
            Section {
                ApplicationSummaryHeader(
                    application: application,
                    personaName: selectedPersona?.name,
                    fitScore: headerFitScore
                )
            }

            Section("Role") {
                TextField("Company", text: $application.company)
                TextField("Title", text: $application.title)
                TextField("Link", text: $application.link)

                Button("Import from URL", systemImage: "arrow.down.doc") {
                    viewModel.isShowingImportSheet = true
                }

                Picker("Status", selection: $application.status) {
                    ForEach(ApplicationStatus.allCases) { status in
                        Text(status.title).tag(status)
                    }
                }
                .onChange(of: application.status) { _, newStatus in
                    application.updateStatus(newStatus)
                }

                HStack {
                    Picker("Persona", selection: $application.personaID) {
                        Text("Unassigned").tag(UUID?.none)
                        ForEach(personas) { persona in
                            Text(persona.name).tag(Optional(persona.id))
                        }
                    }
                    if let personaID = application.personaID, let navigate = navigateToPersona {
                        Button("Go to Persona") { navigate(personaID) }
                            .buttonStyle(.borderless)
                            .foregroundStyle(Color.accentColor)
                            .font(.caption)
                    }
                }
            }

            if readinessIssues.isEmpty == false {
                Section("Workflow Readiness") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Complete the missing pieces below to make downstream drafting and review more trustworthy.")
                            .foregroundStyle(.secondary)
                        ForEach(readinessIssues, id: \.self) { issue in
                            Label(issue, systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }

            Section("Job Description") {
                TextEditor(text: $application.jobDescription)
                    .frame(minHeight: 170)

                HStack {
                    Text("AI Backend: \(aiWorkspace.backend.title)")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Extract Keywords", systemImage: "sparkles") {
                        Task {
                            if let keywords = await viewModel.extractKeywords(from: application.jobDescription, using: aiWorkspace) {
                                application.extractedKeywords = keywords
                                application.updatedAt = .now
                            }
                        }
                    }
                    .disabled(viewModel.keywordState.isRunning || application.jobDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                AsyncFeedbackView(state: viewModel.keywordState)
            }

            Section("Signals") {
                if application.extractedKeywords.isEmpty {
                    Text("No extracted keywords yet.")
                        .foregroundStyle(.secondary)
                } else {
                    FlowTagsView(tags: application.extractedKeywords)
                }
            }

            FitAnalysisSection(application: application, persona: selectedPersona)

            TemplateSelectorSection(
                application: $application,
                templates: templates,
                personas: personas,
                onApplyTemplate: { template in application = template.applyingDefaults(to: application) }
            )

            BulletSearchFormSection(
                application: application,
                persona: selectedPersona,
                viewModel: viewModel,
                aiWorkspace: aiWorkspace
            )

            ResumeVersionsFormSection(
                application: application,
                persona: selectedPersona,
                reviewState: viewModel.reviewState,
                onRunReview: { resume in
                    guard let persona = selectedPersona else { return }
                    Task {
                        if let review = await viewModel.runResumeReview(for: application, resume: resume, persona: persona, using: aiWorkspace) {
                            viewModel.activeSheet = .resumeReview(review)
                        }
                    }
                }
            )

            CoverLetterFormSection(
                application: $application,
                persona: selectedPersona,
                draftContextSummary: draftContextSummary,
                coverLetterState: viewModel.coverLetterState,
                exportedMessage: viewModel.exportedCoverLetterMessage,
                onDraftCoverLetter: {
                    guard let persona = selectedPersona else { return }
                    Task {
                        if let draft = await viewModel.generateCoverLetter(for: application, persona: persona, template: selectedTemplate, using: aiWorkspace) {
                            application.coverLetterDraft = draft.body
                            application.coverLetterRationale = draft.rationale
                            application.coverLetterCitations = draft.citations
                            application.updatedAt = .now
                            viewModel.activeSheet = .coverLetterReview
                        }
                    }
                },
                onReviewDraft: { viewModel.activeSheet = .coverLetterReview },
                onExport: {
                    viewModel.exportedCoverLetterMessage = viewModel.exportCoverLetter(
                        body: application.coverLetterDraft,
                        company: application.company,
                        title: application.title
                    )
                }
            )

            Section("Notes") {
                TextEditor(text: $application.notes)
                    .frame(minHeight: 140)
            }

            Section("Timeline") {
                LabeledContent("Created", value: application.timeline.createdAt.formatted(date: .abbreviated, time: .shortened))
                if let appliedAt = application.timeline.appliedAt {
                    LabeledContent("Applied", value: appliedAt.formatted(date: .abbreviated, time: .shortened))
                }
                if let interviewAt = application.timeline.interviewAt {
                    LabeledContent("Interview", value: interviewAt.formatted(date: .abbreviated, time: .shortened))
                }
                if let offerAt = application.timeline.offerAt {
                    LabeledContent("Offer", value: offerAt.formatted(date: .abbreviated, time: .shortened))
                }
                if let closedAt = application.timeline.closedAt {
                    LabeledContent("Closed", value: closedAt.formatted(date: .abbreviated, time: .shortened))
                }
                LabeledContent("Last Updated", value: application.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }

            Section("Application Attachments") {
                ApplicationAttachmentsView(
                    application: application,
                    importAttachment: importAttachment,
                    deleteAttachment: deleteAttachment
                )
            }

            Section("Record Actions") {
                LabeledContent("State", value: application.isArchived ? "Archived" : "Active")

                Button(application.isArchived ? "Restore Application" : "Archive Application",
                       systemImage: application.isArchived ? "arrow.uturn.backward.circle" : "archivebox") {
                    if application.isArchived { restoreApplication() } else { archiveApplication() }
                }

                Button("Delete Application", systemImage: "trash", role: .destructive) {
                    viewModel.isShowingDeleteConfirmation = true
                }
            }
        }
        .formStyle(.grouped)
        .sheet(item: $viewModel.activeSheet) { sheet in
            switch sheet {
            case .resumeReview(let review):
                NavigationStack {
                    ScrollView {
                        ResumeReviewView(review: review).padding()
                    }
                    .navigationTitle("AI Resume Review")
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { viewModel.activeSheet = nil }
                        }
                    }
                }
                .frame(minWidth: 500, minHeight: 600)
            case .coverLetterReview:
                NavigationStack {
                    CoverLetterReviewSheet(
                        application: $application,
                        persona: selectedPersona,
                        draftContextSummary: draftContextSummary,
                        exportDraft: {
                            viewModel.exportedCoverLetterMessage = viewModel.exportCoverLetter(
                                body: application.coverLetterDraft,
                                company: application.company,
                                title: application.title
                            )
                        }
                    )
                }
                .frame(minWidth: 640, minHeight: 720)
            }
        }
        .sheet(isPresented: $viewModel.isShowingImportSheet) {
            JobImportSheet(
                mode: .updateExisting(applicationID: application.id),
                importer: importer,
                duplicateMatches: duplicateMatches,
                createApplication: { _ in },
                updateApplication: { posting, fields, applicationID in
                    updateFromImport(applicationID, posting, fields)
                },
                manualFallback: { url in
                    application.link = url.absoluteString
                    application.updatedAt = .now
                }
            )
        }
        .task(id: application.personaID) {
            viewModel.resetBulletSearch()
        }
        .confirmationDialog(
            "Delete this application?",
            isPresented: $viewModel.isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Application", role: .destructive) { deleteApplication() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently removes the application record and its stored application-scoped files from RoleForge.")
        }
    }

    // MARK: - Computed helpers

    private var selectedPersona: Persona? {
        guard let personaID = application.personaID else { return nil }
        return personas.first(where: { $0.id == personaID })
    }

    private var selectedTemplate: WorkflowTemplate? {
        guard let templateID = application.appliedTemplateID else { return nil }
        return templates.first(where: { $0.id == templateID })
    }

    private var headerFitScore: FitScore? {
        guard let persona = selectedPersona, !application.extractedKeywords.isEmpty else { return nil }
        return FitScoringEngine.score(jobKeywords: application.extractedKeywords, persona: persona)
    }

    private var extractedResumeContextCount: Int {
        guard let persona = selectedPersona else { return 0 }
        return persona.resumeVersions.reduce(into: 0) { count, resume in
            if AppPersistence.extractedResumeText(for: resume, personaID: persona.id) != nil { count += 1 }
        }
    }

    private var draftContextSummary: DraftContextSummary {
        DraftContextSummary(
            backendTitle: aiWorkspace.backend.title,
            personaName: selectedPersona?.name ?? "Missing",
            personaValueProposition: selectedPersona?.valueProposition ?? "",
            resumeSourceCount: extractedResumeContextCount,
            hasJobDescription: application.jobDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
            templateName: selectedTemplate?.name,
            templateTone: selectedTemplate?.defaults.coverLetterTone,
            templateInstructions: selectedTemplate?.instructionText
        )
    }

    private var readinessIssues: [String] {
        var issues = [String]()
        if application.hasPlaceholderCompany {
            issues.append("Replace the placeholder company name before treating this record as final.")
        }
        if application.hasPlaceholderTitle {
            issues.append("Replace the placeholder role title before using this application downstream.")
        }
        if application.personaID == nil {
            issues.append("Select a persona so drafting and review use the right grounding context.")
        }
        if application.jobDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append("Add a job description before running keyword extraction, grounded review, or cover-letter drafting.")
        }
        if aiWorkspace.backend == .disabled {
            issues.append("AI features are using the disabled backend. Local tracking still works, but drafting and review will be limited.")
        }
        return issues
    }
}
