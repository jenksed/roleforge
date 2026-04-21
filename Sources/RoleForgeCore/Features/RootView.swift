import SwiftUI

public struct RootView: View {
    @Bindable var store: AppStore
    @State private var isShowingCommandPalette = false

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        NavigationSplitView {
            SidebarView(
                selectedSection: $store.selectedSection,
                activeLanePersonaID: $store.activeLanePersonaID,
                personas: store.personas.filter { !$0.isArchived },
                activeApplicationCount: store.applications.filter { !$0.isArchived }.count,
                addPersona: store.addPersona,
                addApplication: store.addApplication
            )
        } content: {
            ContentColumn(store: store)
        } detail: {
            DetailColumn(store: store)
        }
        .navigationTitle(store.selectedSection.title)
        .frame(minWidth: 1120, minHeight: 720)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                OllamaToolbarStatus(
                    status: store.aiWorkspace.ollamaStatus,
                    onStart: { Task { await store.aiWorkspace.startOllama() } },
                    onNavigateToSettings: { store.selectedSection = .settings }
                )
            }
        }
        .overlay {
            Button("") { isShowingCommandPalette = true }
                .keyboardShortcut("k", modifiers: .command)
                .opacity(0)
                .allowsHitTesting(false)
            Button("") { store.selectedSection = .settings }
                .keyboardShortcut(",", modifiers: .command)
                .opacity(0)
                .allowsHitTesting(false)

            if isShowingCommandPalette {
                CommandPaletteView(items: commandPaletteItems, isPresented: $isShowingCommandPalette)
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
        .animation(.easeInOut(duration: 0.15), value: isShowingCommandPalette)
        .task {
            await store.aiWorkspace.startOllamaIfNeeded()
        }
    }

    private var commandPaletteItems: [CommandPaletteItem] {
        var items = [CommandPaletteItem]()

        // Actions
        items.append(CommandPaletteItem(
            label: "New Application",
            systemImage: "plus.app",
            kind: .action
        ) {
            store.addApplication()
            store.selectedSection = .applications
        })
        items.append(CommandPaletteItem(
            label: "New Persona",
            systemImage: "plus.rectangle.on.folder",
            kind: .action
        ) {
            store.addPersona()
            store.selectedSection = .personas
        })

        // Navigation
        for section in AppSection.allCases {
            items.append(CommandPaletteItem(
                label: section.title,
                systemImage: section.systemImage,
                kind: .navigation
            ) {
                store.selectedSection = section
            })
        }

        // Applications (most recent 20)
        let apps = store.applications.filter { !$0.isArchived }
            .sorted { $0.updatedAt > $1.updatedAt }
            .prefix(20)
        for app in apps {
            let appID = app.id
            items.append(CommandPaletteItem(
                label: app.title.isEmpty ? "Untitled Role" : app.title,
                subtitle: app.company.isEmpty ? nil : app.company,
                systemImage: "doc.text",
                kind: .application
            ) {
                store.selectedSection = .applications
                store.selectedApplicationID = appID
            })
        }

        // Personas
        for persona in store.personas.filter({ !$0.isArchived }) {
            let personaID = persona.id
            items.append(CommandPaletteItem(
                label: persona.name,
                subtitle: persona.headline.isEmpty ? nil : persona.headline,
                systemImage: "person.crop.circle",
                kind: .persona
            ) {
                store.selectedSection = .personas
                store.selectedPersonaID = personaID
            })
        }

        return items
    }
}

private struct ContentColumn: View {
    @Bindable var store: AppStore

    var body: some View {
        switch store.selectedSection {
        case .dashboard:
            DashboardView(
                store: store,
                addPersona: store.addPersona,
                addApplication: store.addApplication
            )
        case .queue:
            OpportunityQueueView(
                applications: store.applications.filter { !$0.isArchived },
                personas: store.personas,
                updateStatus: store.updateApplicationStatus,
                appendNote: store.appendNote,
                selectedApplicationID: $store.selectedApplicationID
            )
        case .personas:
            PersonaListView(
                personas: store.filteredPersonas,
                addPersona: store.addPersona,
                selectedPersonaID: $store.selectedPersonaID,
                searchText: $store.personaSearchText,
                showArchived: $store.showArchivedPersonas
            )
        case .applications:
            ApplicationListView(
                applications: store.filteredApplications,
                totalApplicationCount: store.applications.count,
                personas: store.personas,
                addApplication: store.addApplication,
                importer: store.jobImportClient,
                duplicateMatches: store.duplicateApplications,
                createImportedApplication: store.createApplication,
                createManualApplication: { url in
                    store.addApplication(prefillingLink: url.absoluteString)
                },
                updateStatus: store.updateApplicationStatus,
                appendNote: store.appendNote,
                selectedApplicationID: $store.selectedApplicationID,
                searchText: $store.applicationSearchText,
                showArchived: $store.showArchivedApplications,
                statusFilter: $store.applicationStatusFilter,
                activeLanePersonaID: $store.activeLanePersonaID
            )
        case .assets:
            AssetsView(
                personas: store.personas,
                selectedPersonaID: $store.selectedAssetPersonaID
            )
        case .templates:
            TemplatesView(
                templates: store.filteredTemplates,
                personas: store.personas,
                selectedTemplateID: $store.selectedTemplateID,
                searchText: $store.templateSearchText,
                kindFilter: $store.templateKindFilter,
                addTemplate: store.addTemplate
            )
        case .analytics:
            AnalyticsView(store: store)
        case .settings:
            SettingsView(aiWorkspace: store.aiWorkspace)
        }
    }
}

private struct DetailColumn: View {
    @Bindable var store: AppStore

    var body: some View {
        switch store.selectedSection {
        case .dashboard:
            DashboardDetailView(store: store)
        case .queue:
            if let applicationBinding = applicationBinding(for: store.selectedApplicationID) {
                ApplicationDetailView(
                    application: applicationBinding,
                    personas: store.personas,
                    templates: store.templatesForApplication(personaID: applicationBinding.wrappedValue.personaID),
                    aiWorkspace: store.aiWorkspace,
                    importer: store.jobImportClient,
                    duplicateMatches: store.duplicateApplications,
                    updateFromImport: store.updateApplication,
                    importAttachment: store.importAttachment,
                    deleteAttachment: store.deleteAttachment,
                    archiveApplication: store.archiveSelectedApplication,
                    restoreApplication: store.restoreSelectedApplication,
                    deleteApplication: store.deleteSelectedApplication,
                    navigateToPersona: { id in
                        store.selectedPersonaID = id
                        store.selectedSection = .personas
                    }
                )
            } else {
                ContentUnavailableView("No Application Selected", systemImage: "list.bullet.rectangle.portrait")
            }
        case .personas:
            if let personaBinding = binding(for: store.selectedPersonaID) {
                PersonaDetailView(
                    persona: personaBinding,
                    applicationCount: store.applications.filter { $0.personaID == personaBinding.wrappedValue.id && !$0.isArchived }.count,
                    navigateToApplications: {
                        store.activeLanePersonaID = personaBinding.wrappedValue.id
                        store.selectedSection = .applications
                    },
                    importResume: store.importResume,
                    deleteResume: store.deleteResume,
                    archivePersona: store.archiveSelectedPersona,
                    restorePersona: store.restoreSelectedPersona,
                    deletePersona: store.deleteSelectedPersona,
                    syncWithResume: { resume in
                        await store.autoPopulatePersona(id: personaBinding.wrappedValue.id, using: resume)
                    }
                )
            } else {
                ContentUnavailableView("No Persona Selected", systemImage: "person.crop.circle.badge.plus")
            }
        case .applications:
            if let applicationBinding = applicationBinding(for: store.selectedApplicationID) {
                ApplicationDetailView(
                    application: applicationBinding,
                    personas: store.personas,
                    templates: store.templatesForApplication(personaID: applicationBinding.wrappedValue.personaID),
                    aiWorkspace: store.aiWorkspace,
                    importer: store.jobImportClient,
                    duplicateMatches: store.duplicateApplications,
                    updateFromImport: store.updateApplication,
                    importAttachment: store.importAttachment,
                    deleteAttachment: store.deleteAttachment,
                    archiveApplication: store.archiveSelectedApplication,
                    restoreApplication: store.restoreSelectedApplication,
                    deleteApplication: store.deleteSelectedApplication,
                    navigateToPersona: { id in
                        store.selectedPersonaID = id
                        store.selectedSection = .personas
                    }
                )
            } else {
                ContentUnavailableView("No Application Selected", systemImage: "doc.text.magnifyingglass")
            }
        case .assets:
            if let personaBinding = binding(for: store.selectedAssetPersonaID) {
                AssetsDetailView(
                    persona: personaBinding,
                    importResume: store.importResume,
                    deleteResume: store.deleteResume
                )
            } else {
                ContentUnavailableView("No Persona Selected", systemImage: "doc.on.doc")
            }
        case .templates:
            if let templateBinding = templateBinding(for: store.selectedTemplateID) {
                TemplateDetailView(
                    template: templateBinding,
                    personas: store.personas,
                    applicationCount: store.applications.filter { $0.appliedTemplateID == templateBinding.wrappedValue.id && !$0.isArchived }.count,
                    navigateToApplications: {
                        store.templateKindFilter = nil
                        store.selectedSection = .applications
                    },
                    duplicateTemplate: store.duplicateSelectedTemplate,
                    deleteTemplate: store.deleteSelectedTemplate
                )
            } else {
                ContentUnavailableView(
                    "No Template Selected",
                    systemImage: "doc.text.magnifyingglass",
                    description: Text("Create a template to define reusable drafting and tailoring guidance.")
                )
            }
        case .analytics:
            AnalyticsDetailView(store: store)
        case .settings:
            SettingsDetailView(aiWorkspace: store.aiWorkspace)
        }
    }

    private func binding(for id: Persona.ID?) -> Binding<Persona>? {
        guard let id, let index = store.personas.firstIndex(where: { $0.id == id }) else { return nil }
        return $store.personas[index]
    }

    private func applicationBinding(for id: ApplicationRecord.ID?) -> Binding<ApplicationRecord>? {
        guard let id, let index = store.applications.firstIndex(where: { $0.id == id }) else { return nil }
        return $store.applications[index]
    }

    private func templateBinding(for id: WorkflowTemplate.ID?) -> Binding<WorkflowTemplate>? {
        guard let id, let index = store.templates.firstIndex(where: { $0.id == id }) else { return nil }
        return $store.templates[index]
    }
}

private struct OllamaToolbarStatus: View {
    let status: AIWorkspace.OllamaStatus
    let onStart: () -> Void
    let onNavigateToSettings: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Button(action: onNavigateToSettings) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(dotColor)
                        .frame(width: 7, height: 7)
                    Text(status == .starting ? "Starting…" : "Ollama")
                        .font(.caption.weight(.medium))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.quaternary, in: Capsule())
            }
            .buttonStyle(.plain)
            .help(helpText)

            if status == .unreachable {
                Button(action: onStart) {
                    Image(systemName: "play.circle.fill")
                        .foregroundStyle(.orange)
                        .font(.body)
                }
                .buttonStyle(.plain)
                .help("Start Ollama")
            }

            if status == .starting {
                ProgressView()
                    .controlSize(.mini)
                    .scaleEffect(0.8)
            }
        }
    }

    private var dotColor: Color {
        switch status {
        case .unknown: return .secondary
        case .running: return .green
        case .unreachable: return .red
        case .starting: return .orange
        }
    }

    private var helpText: String {
        switch status {
        case .unknown: return "Ollama status unknown — open Settings to check"
        case .running: return "Ollama is running"
        case .unreachable: return "Ollama is not running"
        case .starting: return "Ollama is starting…"
        }
    }
}

