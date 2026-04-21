import SwiftUI

// Implements: V4B-F02
struct OpportunityQueueView: View {

    enum SortMode: String, CaseIterable, Identifiable {
        case fitScore = "Fit Score"
        case lastActivity = "Last Activity"
        case status = "Status"
        var id: Self { self }
    }

    let applications: [ApplicationRecord]
    let personas: [Persona]
    let updateStatus: (ApplicationStatus, UUID) -> Void
    let appendNote: (String, UUID) -> Void
    @Binding var selectedApplicationID: ApplicationRecord.ID?
    @State private var sortMode: SortMode = .fitScore

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()

            if applications.isEmpty {
                emptyState
            } else {
                List(sortedEntries, id: \.application.id, selection: $selectedApplicationID) { entry in
                    QueueRow(
                        entry: entry,
                        updateStatus: { status in updateStatus(status, entry.application.id) },
                        appendNote: { note in appendNote(note, entry.application.id) }
                    )
                }
            }
        }
    }

    // MARK: - Toolbar

    private var toolbar: some View {
        HStack(spacing: 10) {
            Picker("Sort", selection: $sortMode) {
                ForEach(SortMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.menu)
            .fixedSize()

            Spacer()

            Text("\(applications.count) opportunit\(applications.count == 1 ? "y" : "ies")")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .monospacedDigit()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    // MARK: - Sorted entries

    struct QueueEntry: Identifiable {
        var id: ApplicationRecord.ID { application.id }
        let application: ApplicationRecord
        let score: FitScore?
    }

    private var sortedEntries: [QueueEntry] {
        let entries = applications.map { app -> QueueEntry in
            let persona = personas.first(where: { $0.id == app.personaID })
            let score: FitScore? = (persona != nil && !app.extractedKeywords.isEmpty)
                ? FitScoringEngine.score(jobKeywords: app.extractedKeywords, persona: persona!)
                : nil
            return QueueEntry(application: app, score: score)
        }

        switch sortMode {
        case .fitScore:
            return entries.sorted {
                ($0.score?.score ?? -1) > ($1.score?.score ?? -1)
            }
        case .lastActivity:
            return entries.sorted { $0.application.updatedAt > $1.application.updatedAt }
        case .status:
            return entries.sorted {
                $0.application.status.sortOrder < $1.application.status.sortOrder
            }
        }
    }

    // MARK: - Empty state

    private var emptyState: some View {
        ContentUnavailableView(
            "No Opportunities",
            systemImage: "list.bullet.rectangle.portrait",
            description: Text("Create an application or import a job URL to start tracking opportunities.")
        )
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Queue row

private struct QueueRow: View {
    let entry: OpportunityQueueView.QueueEntry
    let updateStatus: (ApplicationStatus) -> Void
    let appendNote: (String) -> Void

    @State private var isShowingStatusPopover = false
    @State private var isShowingNotePopover = false
    @State private var noteText = ""

    private var application: ApplicationRecord { entry.application }
    private var score: FitScore? { entry.score }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            fitScoreBadge
                .frame(width: 52)

            VStack(alignment: .leading, spacing: 3) {
                Text(application.title)
                    .font(.headline)
                    .lineLimit(1)
                Text(application.company)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(application.updatedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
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
    }

    @ViewBuilder
    private var fitScoreBadge: some View {
        if let score {
            VStack(spacing: 1) {
                Text("\(score.scorePercent)%")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor(score.score))
                Text(score.confidence == .low ? "low" : "fit")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.3)
            }
            .help(score.confidence.explanation)
        } else {
            VStack(spacing: 1) {
                Text("—")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.tertiary)
                Text("no data")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.tertiary)
                    .textCase(.uppercase)
                    .tracking(0.3)
            }
            .help("Assign a persona and extract keywords to enable fit scoring.")
        }
    }

    private func scoreColor(_ score: Double) -> Color {
        if score >= 0.7 { return .green }
        if score >= 0.4 { return .orange }
        return .red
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

// MARK: - ApplicationStatus sort order

private extension ApplicationStatus {
    var sortOrder: Int {
        switch self {
        case .interview: return 0
        case .offer: return 1
        case .applied: return 2
        case .readyToApply: return 3
        case .drafting: return 4
        case .prospect: return 5
        case .closed: return 6
        }
    }
}
