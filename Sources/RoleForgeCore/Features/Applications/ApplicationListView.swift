import SwiftUI

struct ApplicationListView: View {
    let applications: [ApplicationRecord]
    let totalApplicationCount: Int
    let personas: [Persona]
    let addApplication: () -> Void
    let importer: any JobImportClient
    let duplicateMatches: (ImportedJobPosting, UUID?) -> [ApplicationRecord]
    let createImportedApplication: (ImportedJobPosting) -> Void
    let createManualApplication: (URL) -> Void
    let updateStatus: (ApplicationStatus, UUID) -> Void
    let appendNote: (String, UUID) -> Void
    @Binding var selectedApplicationID: ApplicationRecord.ID?
    @Binding var searchText: String
    @Binding var showArchived: Bool
    @Binding var statusFilter: AppStore.ApplicationStatusFilter
    @Binding var activeLanePersonaID: UUID?
    @State private var isShowingImportSheet = false

    var body: some View {
        VStack(spacing: 0) {
            SectionExplanation(
                text: "Job opportunities you're tracking. Link each to a persona to unlock fit scoring, gap analysis, and AI-drafted cover letters grounded in that lane."
            )

            if let activeLanePersonaID,
               let activeLane = personas.first(where: { $0.id == activeLanePersonaID }) {
                HStack(spacing: 8) {
                    Image(systemName: "person.crop.circle.fill")
                        .foregroundStyle(Color.accentColor)
                        .font(.callout)
                    Text(activeLane.name)
                        .font(.subheadline.weight(.semibold))
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Text(activeLane.headline.isEmpty ? "Lane active" : activeLane.headline)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer()
                    Button("Show All Lanes") {
                        self.activeLanePersonaID = nil
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Color.accentColor.opacity(0.07))
            }

            HStack(spacing: 10) {
                Picker("Status", selection: $statusFilter) {
                    ForEach(AppStore.ApplicationStatusFilter.allCases) { filter in
                        Text(filter.title).tag(filter)
                    }
                }
                .pickerStyle(.menu)
                .fixedSize()

                Spacer()

                Text("\(applications.count) shown")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .monospacedDigit()

                Divider().frame(height: 16)

                Toggle("Archived", isOn: $showArchived)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .labelsHidden()
                    .help("Show archived applications")

                Button(action: addApplication) {
                    Label("New", systemImage: "plus")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Button {
                    isShowingImportSheet = true
                } label: {
                    Label("Import", systemImage: "arrow.down.doc")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .keyboardShortcut("i", modifiers: [.command, .shift])
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Divider()

            if applications.isEmpty {
                if totalApplicationCount > 0 {
                    ContentUnavailableView(
                        "No Matching Applications",
                        systemImage: "line.3.horizontal.decrease.circle",
                        description: Text("Try adjusting the status filter, search text, or archived toggle to find what you're looking for.")
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    VStack(spacing: 16) {
                        ContentUnavailableView(
                            activeLanePersonaID != nil ? "No Applications in This Lane" : "No Applications",
                            systemImage: "briefcase",
                            description: Text(
                                activeLanePersonaID != nil
                                ? "This lane has no applications yet. Create one and it will be assigned here automatically."
                                : "Create an application manually or import a supported job URL to start tracking a real opportunity."
                            )
                        )

                        HStack {
                            Button("New Application", action: addApplication)
                            Button("Import from URL") { isShowingImportSheet = true }
                        }
                    }
                    .frame(maxHeight: .infinity)
                }
            } else {
                List(applications, selection: $selectedApplicationID) { application in
                    ApplicationRow(
                        application: application,
                        personaName: personaName(for: application.personaID),
                        coverLetterDraft: application.coverLetterDraft,
                        updateStatus: { status in updateStatus(status, application.id) },
                        appendNote: { note in appendNote(note, application.id) }
                    )
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search applications")
        .sheet(isPresented: $isShowingImportSheet) {
            JobImportSheet(
                mode: .createNew,
                importer: importer,
                duplicateMatches: duplicateMatches,
                createApplication: createImportedApplication,
                updateApplication: { _, _, _ in },
                manualFallback: createManualApplication
            )
        }
    }

    private func personaName(for id: UUID?) -> String {
        guard let id, let persona = personas.first(where: { $0.id == id }) else {
            return "Unassigned"
        }
        return persona.name
    }
}

// Implements: V4B-F07-S02, V4B-F13, V41B-F07
private struct ApplicationRow: View {
    let application: ApplicationRecord
    let personaName: String
    let coverLetterDraft: String
    let updateStatus: (ApplicationStatus) -> Void
    let appendNote: (String) -> Void

    @State private var isShowingStatusPopover = false
    @State private var isShowingNotePopover = false
    @State private var noteText = ""

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            priorityIndicator
                .frame(width: 6)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(application.title)
                        .font(.headline)
                        .lineLimit(1)
                    if application.isArchived {
                        StatusBadge(title: "Archived")
                    }
                }
                Text(application.company)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Image(systemName: "person.crop.circle")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    Text(personaName)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    if isStale {
                        Image(systemName: "clock.badge.exclamationmark")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                            .help("No activity in over 14 days")
                    }
                }
            }

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                Button {
                    isShowingNotePopover = true
                } label: {
                    Image(systemName: "note.text.badge.plus")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .help("Add a quick note")
                .popover(isPresented: $isShowingNotePopover, arrowEdge: .trailing) {
                    QuickNotePopover(text: $noteText) {
                        appendNote(noteText)
                        noteText = ""
                        isShowingNotePopover = false
                    }
                }

                Button {
                    isShowingStatusPopover = true
                } label: {
                    StatusBadge(title: application.status.title, color: statusColor(for: application.status))
                }
                .buttonStyle(.plain)
                .help("Change status")
                .popover(isPresented: $isShowingStatusPopover, arrowEdge: .trailing) {
                    StatusPickerPopover(currentStatus: application.status) { newStatus in
                        updateStatus(newStatus)
                        isShowingStatusPopover = false
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            Menu("Set Status") {
                ForEach(ApplicationStatus.allCases) { status in
                    Button(status.title) { updateStatus(status) }
                        .disabled(application.status == status)
                }
            }
            if coverLetterDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                Divider()
                Button("Copy Cover Letter") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(coverLetterDraft, forType: .string)
                }
            }
        }
    }

    @ViewBuilder
    private var priorityIndicator: some View {
        switch application.status {
        case .interview:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.orange)
        case .offer:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.green)
        case .readyToApply:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.indigo)
        default:
            Color.clear
        }
    }

    private var isStale: Bool {
        guard !application.isArchived,
              application.status != .closed,
              application.status != .offer else { return false }
        return Calendar.current.dateComponents([.day], from: application.updatedAt, to: .now).day ?? 0 > 14
    }

    private func statusColor(for status: ApplicationStatus) -> Color {
        switch status {
        case .prospect: return .secondary
        case .drafting: return .blue
        case .readyToApply: return .indigo
        case .applied: return .teal
        case .interview: return .orange
        case .offer: return .green
        case .closed: return .secondary
        }
    }
}

