import SwiftUI

struct AnalyticsView: View {
    let store: AppStore

    private var visibleApplications: [ApplicationRecord] {
        store.applications.filter { !$0.isArchived }
    }

    private var activeApplications: [ApplicationRecord] {
        visibleApplications.filter { $0.status != .closed }
    }

    private var appliedApplications: [ApplicationRecord] {
        visibleApplications.filter { application in
            [.applied, .interview, .offer].contains(application.status)
        }
    }

    private var interviewApplications: [ApplicationRecord] {
        visibleApplications.filter { [.interview, .offer].contains($0.status) }
    }

    private var offerApplications: [ApplicationRecord] {
        visibleApplications.filter { $0.status == .offer }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Analytics")
                        .font(.largeTitle.bold())
                    Text("Track pipeline volume, conversion, and persona concentration from your current application records.")
                        .foregroundStyle(.secondary)
                }

                if visibleApplications.isEmpty {
                    ContentUnavailableView(
                        "No Application Data",
                        systemImage: "chart.bar.xaxis",
                        description: Text("Create or unarchive applications to generate analytics.")
                    )
                } else {
                    analyticsGrid
                    statusBreakdown
                    personaBreakdown
                    recentActivity
                }
            }
            .padding(24)
        }
    }

    private var analyticsGrid: some View {
        Grid(horizontalSpacing: 16, verticalSpacing: 16) {
            GridRow {
                AnalyticsMetricCard(
                    title: "Active Pipeline",
                    value: "\(activeApplications.count)",
                    detail: ratioText(activeApplications.count, of: visibleApplications.count),
                    accent: .blue
                )
                AnalyticsMetricCard(
                    title: "Applied+",
                    value: "\(appliedApplications.count)",
                    detail: ratioText(appliedApplications.count, of: visibleApplications.count),
                    accent: .green
                )
            }

            GridRow {
                AnalyticsMetricCard(
                    title: "Interview Rate",
                    value: percentText(interviewApplications.count, of: visibleApplications.count),
                    detail: "\(interviewApplications.count) of \(visibleApplications.count) applications",
                    accent: .orange
                )
                AnalyticsMetricCard(
                    title: "Offer Rate",
                    value: percentText(offerApplications.count, of: visibleApplications.count),
                    detail: "\(offerApplications.count) of \(visibleApplications.count) applications",
                    accent: .pink
                )
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statusBreakdown: some View {
        AnalyticsSection(title: "Status Breakdown", subtitle: "Current application distribution by stage.") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(ApplicationStatus.allCases) { status in
                    let count = visibleApplications.filter { $0.status == status }.count
                    AnalyticsBarRow(
                        label: status.title,
                        valueText: "\(count)",
                        progress: progress(for: count, total: visibleApplications.count)
                    )
                }
            }
        }
    }

    private var personaBreakdown: some View {
        AnalyticsSection(title: "Persona Concentration", subtitle: "Which persona lanes are carrying the pipeline.") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(personaCounts, id: \.name) { item in
                    AnalyticsBarRow(
                        label: item.name,
                        valueText: "\(item.count)",
                        progress: progress(for: item.count, total: visibleApplications.count)
                    )
                }
            }
        }
    }

    private var recentActivity: some View {
        AnalyticsSection(title: "Recent Activity", subtitle: "Most recently updated application records.") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(visibleApplications.sorted(by: { $0.updatedAt > $1.updatedAt }).prefix(5)) { application in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(application.title)
                                .font(.headline)
                            Text(application.company)
                                .foregroundStyle(.secondary)
                            Text("Updated \(application.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }

                        Spacer()

                        Text(application.status.title)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.quaternary, in: Capsule())
                    }
                    .padding(14)
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    private var personaCounts: [(name: String, count: Int)] {
        let counts = Dictionary(grouping: visibleApplications, by: { store.personaName(for: $0.personaID) })
            .map { (name: $0.key, count: $0.value.count) }
            .sorted { lhs, rhs in
                if lhs.count == rhs.count {
                    return lhs.name < rhs.name
                }
                return lhs.count > rhs.count
            }

        return counts
    }

    private func progress(for count: Int, total: Int) -> Double {
        guard total > 0 else { return 0 }
        return Double(count) / Double(total)
    }

    private func ratioText(_ value: Int, of total: Int) -> String {
        "\(value) of \(total) applications"
    }

    private func percentText(_ value: Int, of total: Int) -> String {
        guard total > 0 else { return "0%" }
        return "\(Int((Double(value) / Double(total) * 100).rounded()))%"
    }
}

struct AnalyticsDetailView: View {
    let store: AppStore

    private var visibleApplications: [ApplicationRecord] {
        store.applications.filter { !$0.isArchived }
    }

    private var topPersona: String {
        let counts = Dictionary(grouping: visibleApplications, by: { store.personaName(for: $0.personaID) })
            .map { (name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
        return counts.first?.name ?? "None"
    }

    private var mostCommonStatus: String {
        let counts = Dictionary(grouping: visibleApplications, by: \.status)
            .map { (status: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
        return counts.first?.status.title ?? "None"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Analytics Summary")
                .font(.largeTitle.bold())

            Text("High-level signal from your current pipeline without leaving the split view.")
                .foregroundStyle(.secondary)

            Divider()

            LabeledContent("Visible applications", value: "\(visibleApplications.count)")
            LabeledContent("Archived applications", value: "\(store.applications.filter(\.isArchived).count)")
            LabeledContent("Top persona lane", value: topPersona)
            LabeledContent("Most common stage", value: mostCommonStatus)

            Spacer()
        }
        .padding(24)
    }
}

private struct AnalyticsSection<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.weight(.semibold))
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            content
        }
    }
}

private struct AnalyticsMetricCard: View {
    let title: String
    let value: String
    let detail: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
            Capsule()
                .fill(accent.gradient)
                .frame(width: 84, height: 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            LinearGradient(
                colors: [accent.opacity(0.18), Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 18)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(.quaternary, lineWidth: 1)
        )
    }
}

private struct AnalyticsBarRow: View {
    let label: String
    let valueText: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                Spacer()
                Text(valueText)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: progress)
                .tint(.accentColor)
        }
    }
}
