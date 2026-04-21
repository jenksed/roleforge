import Foundation
import Observation

@MainActor
@Observable
public final class AppStore {
    public enum PersonaSyncResult: Equatable, Sendable {
        case updated
        case noChanges
        case noResumeText
        case backendUnavailable
        case failed

        public var message: String {
            switch self {
            case .updated:
                "Persona fields were updated from the latest resume."
            case .noChanges:
                "AI Sync completed, but existing persona fields were already more complete."
            case .noResumeText:
                "AI Sync could not find extracted resume text. Re-import a readable PDF, DOC, or TXT resume."
            case .backendUnavailable:
                "Persona AI Sync requires an active Ollama Local backend in this build."
            case .failed:
                "Persona AI Sync failed. Verify the local model runtime is available and try again."
            }
        }

        public var isError: Bool {
            switch self {
            case .updated, .noChanges: false
            case .noResumeText, .backendUnavailable, .failed: true
            }
        }
    }

    public enum ApplicationStatusFilter: String, CaseIterable, Identifiable {
        case all, active, prospect, drafting, readyToApply, applied, interview, offer, closed

        public var id: Self { self }

        public var title: String {
            switch self {
            case .all: "All Statuses"
            case .active: "Active Only"
            case .prospect: ApplicationStatus.prospect.title
            case .drafting: ApplicationStatus.drafting.title
            case .readyToApply: ApplicationStatus.readyToApply.title
            case .applied: ApplicationStatus.applied.title
            case .interview: ApplicationStatus.interview.title
            case .offer: ApplicationStatus.offer.title
            case .closed: ApplicationStatus.closed.title
            }
        }
    }

    // MARK: - Navigation coordinator

    public let navigationCoordinator: NavigationCoordinator

    public var selectedSection: AppSection {
        get { navigationCoordinator.selectedSection }
        set { navigationCoordinator.selectedSection = newValue }
    }
    public var selectedPersonaID: Persona.ID? {
        get { navigationCoordinator.selectedPersonaID }
        set { navigationCoordinator.selectedPersonaID = newValue }
    }
    public var selectedApplicationID: ApplicationRecord.ID? {
        get { navigationCoordinator.selectedApplicationID }
        set { navigationCoordinator.selectedApplicationID = newValue }
    }
    public var selectedAssetPersonaID: Persona.ID? {
        get { navigationCoordinator.selectedAssetPersonaID }
        set { navigationCoordinator.selectedAssetPersonaID = newValue }
    }
    public var selectedTemplateID: WorkflowTemplate.ID? {
        get { navigationCoordinator.selectedTemplateID }
        set { navigationCoordinator.selectedTemplateID = newValue }
    }
    public var activeLanePersonaID: UUID? {
        get { navigationCoordinator.activeLanePersonaID }
        set { navigationCoordinator.activeLanePersonaID = newValue }
    }

    // MARK: - Filter / search state

    public var personaSearchText = ""
    public var showArchivedPersonas = true
    public var applicationSearchText = ""
    public var showArchivedApplications = true
    public var applicationStatusFilter: ApplicationStatusFilter = .all
    public var templateSearchText = ""
    public var templateKindFilter: WorkflowTemplate.Kind?

    // MARK: - Persistent flags

    public var dismissedRecommendationIDs: Set<UUID> = [] {
        didSet { persist() }
    }
    public var hasSeenWorkflowGuide = false {
        didSet { persist() }
    }

    // MARK: - Sub-stores (internal — views must not depend on these directly)

    internal let personaStore: PersonaStore
    internal let applicationStore: ApplicationStore
    internal let templateStore: TemplateStore

    // MARK: - Forwarded data arrays

    public var personas: [Persona] {
        get { personaStore.personas }
        set { personaStore.personas = newValue }
    }

    public var applications: [ApplicationRecord] {
        get { applicationStore.applications }
        set { applicationStore.applications = newValue }
    }

    public var templates: [WorkflowTemplate] {
        get { templateStore.templates }
        set { templateStore.templates = newValue }
    }

    // MARK: - Services

    public let aiWorkspace: AIWorkspace
    public let jobImportClient: any JobImportClient

    // MARK: - Init

    public init(
        personas: [Persona] = [],
        applications: [ApplicationRecord] = [],
        templates: [WorkflowTemplate] = [],
        aiWorkspace: AIWorkspace? = nil,
        jobImportClient: any JobImportClient = HTMLJobImporter(),
        navigator: NavigationCoordinator? = nil,
        loadPersistedSnapshot: Bool = true
    ) {
        let snapshot = loadPersistedSnapshot ? AppPersistence.loadSnapshot() : nil

        let loadedPersonas = snapshot?.personas ?? personas
        let loadedApplications = snapshot?.applications ?? applications
        let loadedTemplates = snapshot?.templates ?? templates

        personaStore = PersonaStore(personas: loadedPersonas)
        applicationStore = ApplicationStore(applications: loadedApplications)
        templateStore = TemplateStore(templates: loadedTemplates)

        self.hasSeenWorkflowGuide = snapshot?.hasSeenWorkflowGuide ?? false
        self.dismissedRecommendationIDs = snapshot?.dismissedRecommendationIDs ?? []
        self.aiWorkspace = aiWorkspace ?? AIWorkspace()
        self.jobImportClient = jobImportClient
        self.navigationCoordinator = navigator ?? NavigationCoordinator(
            selectedPersonaID: loadedPersonas.first?.id,
            selectedApplicationID: loadedApplications.first?.id,
            selectedAssetPersonaID: loadedPersonas.first?.id,
            selectedTemplateID: loadedTemplates.first?.id
        )

        personaStore.onChange = { [weak self] in self?.persistAndRepair() }
        applicationStore.onChange = { [weak self] in self?.persistAndRepair() }
        templateStore.onChange = { [weak self] in self?.persistAndRepair() }

        persist()
    }

    // MARK: - Persona operations

    public func addPersona() {
        let id = personaStore.addNew()
        selectedSection = .personas
        selectedPersonaID = id
    }

    public func archiveSelectedPersona() {
        guard let selectedPersonaID else { return }
        personaStore.archive(id: selectedPersonaID)
    }

    public func restoreSelectedPersona() {
        guard let selectedPersonaID else { return }
        personaStore.restore(id: selectedPersonaID)
    }

    public func deleteSelectedPersona() {
        guard let selectedPersonaID else { return }
        personaStore.delete(id: selectedPersonaID)
        applicationStore.nullifyPersona(selectedPersonaID)
    }

    public func importResume(from sourceURL: URL, for personaID: UUID, as fileType: ResumeVersion.FileType) throws {
        try personaStore.importResume(from: sourceURL, for: personaID, as: fileType)
        guard let resume = personaStore.personas.first(where: { $0.id == personaID })?.resumeVersions.first(where: { $0.fileType == fileType }) else { return }
        Task { await autoPopulatePersona(id: personaID, using: resume) }
    }

    public func autoPopulatePersona(id: UUID, using resume: ResumeVersion) async -> PersonaSyncResult {
        await personaStore.autoPopulate(id: id, using: resume, aiWorkspace: aiWorkspace)
    }

    public func deleteResume(for personaID: UUID, fileType: ResumeVersion.FileType) {
        personaStore.deleteResume(for: personaID, fileType: fileType)
    }

    public func updatePersona(id: UUID, mutate: (inout Persona) throws -> Void) throws {
        try personaStore.update(id: id, mutate: mutate)
    }

    public func personaName(for id: UUID?) -> String {
        personaStore.name(for: id)
    }

    // MARK: - Application operations

    public func addApplication() {
        let id = applicationStore.addNew(personaID: activeLanePersonaID ?? selectedPersonaID)
        selectedSection = .applications
        selectedApplicationID = id
    }

    public func addApplication(prefillingLink urlString: String) {
        let id = applicationStore.addNew(personaID: activeLanePersonaID ?? selectedPersonaID, link: urlString)
        selectedSection = .applications
        selectedApplicationID = id
    }

    public func createApplication(from posting: ImportedJobPosting) {
        let id = applicationStore.create(from: posting)
        selectedSection = .applications
        selectedApplicationID = id
    }

    public func updateApplication(id: UUID, from posting: ImportedJobPosting, replacing fields: ImportedFieldSet) {
        applicationStore.update(id: id, from: posting, replacing: fields)
        selectedSection = .applications
        selectedApplicationID = id
    }

    public func updateApplicationStatus(_ status: ApplicationStatus, for id: UUID) {
        applicationStore.updateStatus(status, for: id)
    }

    public func archiveSelectedApplication() {
        guard let selectedApplicationID else { return }
        applicationStore.archive(id: selectedApplicationID)
    }

    public func restoreSelectedApplication() {
        guard let selectedApplicationID else { return }
        applicationStore.restore(id: selectedApplicationID)
    }

    public func deleteSelectedApplication() {
        guard let selectedApplicationID else { return }
        applicationStore.delete(id: selectedApplicationID)
    }

    public func appendNote(_ text: String, to id: UUID) {
        applicationStore.appendNote(text, to: id)
    }

    public func importAttachment(from sourceURL: URL, for applicationID: UUID) throws {
        try applicationStore.importAttachment(from: sourceURL, for: applicationID)
    }

    public func deleteAttachment(_ attachmentID: UUID, for applicationID: UUID) {
        applicationStore.deleteAttachment(attachmentID, for: applicationID)
    }

    public func duplicateApplications(for posting: ImportedJobPosting, excluding applicationID: UUID? = nil) -> [ApplicationRecord] {
        applicationStore.duplicates(for: posting, excluding: applicationID)
    }

    // MARK: - Template operations

    public func addTemplate() {
        let id = templateStore.addNew(personaID: selectedPersonaID)
        selectedSection = .templates
        selectedTemplateID = id
    }

    public func duplicateSelectedTemplate() {
        guard let selectedTemplateID else { return }
        if let newID = templateStore.duplicate(id: selectedTemplateID) {
            self.selectedTemplateID = newID
        }
        selectedSection = .templates
    }

    public func deleteSelectedTemplate() {
        guard let selectedTemplateID else { return }
        templateStore.delete(id: selectedTemplateID)
    }

    public func templatesForApplication(personaID: UUID?) -> [WorkflowTemplate] {
        templateStore.templatesForApplication(personaID: personaID)
    }

    // MARK: - Recommendations

    public var recommendations: [Recommendation] {
        var result = [Recommendation]()
        for app in applications where !app.isArchived {
            let persona = app.personaID.flatMap { id in personas.first(where: { $0.id == id }) }

            if let persona, !app.extractedKeywords.isEmpty,
               app.status == .prospect || app.status == .drafting {
                let score = FitScoringEngine.score(jobKeywords: app.extractedKeywords, persona: persona)
                if score.scorePercent >= 70 {
                    result.append(Recommendation(
                        applicationID: app.id,
                        applicationTitle: app.title,
                        applicationCompany: app.company,
                        reason: .highFitInactive(fitPercent: score.scorePercent)
                    ))
                }
            }

            if app.status != .closed && app.status != .offer {
                let days = Calendar.current.dateComponents([.day], from: app.updatedAt, to: .now).day ?? 0
                if days > 14 {
                    result.append(Recommendation(
                        applicationID: app.id,
                        applicationTitle: app.title,
                        applicationCompany: app.company,
                        reason: .staleApplication(daysSinceActivity: days)
                    ))
                }
            }

            if app.personaID == nil && app.status != .closed {
                result.append(Recommendation(
                    applicationID: app.id,
                    applicationTitle: app.title,
                    applicationCompany: app.company,
                    reason: .pendingStep(description: "Assign a persona to enable fit scoring and drafting")
                ))
            }
        }
        return result.filter { !dismissedRecommendationIDs.contains($0.applicationID) }
    }

    public func dismissRecommendation(_ recommendation: Recommendation) {
        dismissedRecommendationIDs.insert(recommendation.applicationID)
    }

    // MARK: - Persistence

    private func persist() {
        AppPersistence.saveSnapshot(
            personas: personaStore.personas,
            applications: applicationStore.applications,
            templates: templateStore.templates,
            hasSeenWorkflowGuide: hasSeenWorkflowGuide,
            dismissedRecommendationIDs: dismissedRecommendationIDs
        )
    }

    private func persistAndRepair() {
        persist()
        repairSelection()
    }

    private func repairSelection() {
        if let id = selectedPersonaID, !personaStore.personas.contains(where: { $0.id == id }) {
            selectedPersonaID = personaStore.personas.first?.id
        }
        if selectedPersonaID == nil { selectedPersonaID = personaStore.personas.first?.id }

        if let id = selectedApplicationID, !applicationStore.applications.contains(where: { $0.id == id }) {
            selectedApplicationID = applicationStore.applications.first?.id
        }
        if selectedApplicationID == nil { selectedApplicationID = applicationStore.applications.first?.id }

        if let id = selectedAssetPersonaID, !personaStore.personas.contains(where: { $0.id == id }) {
            selectedAssetPersonaID = personaStore.personas.first?.id
        }
        if selectedAssetPersonaID == nil { selectedAssetPersonaID = personaStore.personas.first?.id }

        if let id = selectedTemplateID, !templateStore.templates.contains(where: { $0.id == id }) {
            selectedTemplateID = templateStore.templates.first?.id
        }
        if selectedTemplateID == nil { selectedTemplateID = templateStore.templates.first?.id }
    }
}
