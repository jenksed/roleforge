import SwiftUI

// Implements: V4B-F07-S01
struct ApplicationSummaryHeader: View {
    let application: ApplicationRecord
    let personaName: String?
    let fitScore: FitScore?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(application.title.isEmpty ? "Untitled Role" : application.title)
                        .font(.title2.weight(.semibold))
                        .lineLimit(2)
                    Text(application.company.isEmpty ? "Unknown Company" : application.company)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
                StatusBadge(title: application.status.title, color: statusColor(for: application.status))
                    .padding(.top, 3)
            }

            Divider()

            HStack(spacing: 16) {
                if let personaName {
                    Label(personaName, systemImage: "person.crop.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else {
                    Label("No persona", systemImage: "person.crop.circle")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                if let score = fitScore {
                    HStack(spacing: 4) {
                        Image(systemName: "chart.bar.fill")
                            .font(.caption2)
                        Text("\(score.scorePercent)% fit")
                    }
                    .font(.caption)
                    .foregroundStyle(scoreColor(score.score))
                    .help(score.confidence.explanation)
                }

                Spacer()

                Text("Updated \(application.updatedAt.formatted(.relative(presentation: .named)))")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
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

    private func scoreColor(_ score: Double) -> Color {
        if score >= 0.7 { return .green }
        if score >= 0.4 { return .orange }
        return .red
    }
}
