import SwiftUI

// Implements: V4B-F01, V4B-F03, V4B-F08-S02
struct FitAnalysisSection: View {
    let application: ApplicationRecord
    let persona: Persona?

    private var fitScore: FitScore? {
        guard let persona, !application.extractedKeywords.isEmpty else { return nil }
        return FitScoringEngine.score(jobKeywords: application.extractedKeywords, persona: persona)
    }

    private var gapReport: GapReport? {
        guard let persona, !application.extractedKeywords.isEmpty else { return nil }
        return FitScoringEngine.gapReport(jobKeywords: application.extractedKeywords, persona: persona)
    }

    var body: some View {
        Section("Fit Analysis") {
            if persona == nil {
                emptyStateView(
                    message: "Select a persona to see fit analysis.",
                    detail: "Fit scoring compares this job's requirements against your persona's keywords and bullets."
                )
            } else if application.extractedKeywords.isEmpty {
                emptyStateView(
                    message: "Extract keywords to see fit analysis.",
                    detail: "Use Extract Keywords on the job description above to enable fit scoring."
                )
            } else if let score = fitScore, let gaps = gapReport {
                fitScoreView(score)
                if !gaps.isEmpty {
                    gapReportView(gaps)
                }
            }
        }
    }

    // MARK: - Score view

    private func fitScoreView(_ score: FitScore) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(score.scorePercent)%")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor(score.score))
                    .help("Fit score: matched keywords + 0.5 × partial matches, divided by total job keywords. ≥70% is strong, 40–69% is moderate, <40% is weak.")
                Text("fit score")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                confidenceBadge(score.confidence)
            }

            HStack(spacing: 16) {
                scoreChip(count: score.matchedKeywords.count, label: "matched", color: .green)
                    .help("All tokens in this keyword appear in your persona's bullets.")
                if !score.partialKeywords.isEmpty {
                    scoreChip(count: score.partialKeywords.count, label: "partial", color: .orange)
                        .help("Some tokens in this keyword appear in your persona's bullets. Counts as half a match.")
                }
                scoreChip(count: score.unmatchedKeywords.count, label: "missing", color: .red)
                    .help("None of this keyword's tokens appear in your persona's bullets. Add a bullet to close the gap.")
            }
        }
        .padding(.vertical, 4)
    }

    private func scoreColor(_ score: Double) -> Color {
        if score >= 0.7 { return .green }
        if score >= 0.4 { return .orange }
        return .red
    }

    private func scoreChip(count: Int, label: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Text("\(count)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func confidenceBadge(_ confidence: FitScore.Confidence) -> some View {
        Text(confidence.label)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(.quaternary, in: Capsule())
            .help(confidence.explanation)
    }

    // MARK: - Gap report view

    private func gapReportView(_ report: GapReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Divider()

            if !report.gaps.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gaps")
                        .font(.subheadline.weight(.semibold))
                        .help("Keywords from the job description with no or weak coverage in your persona's bullets.")

                    ForEach(report.gaps, id: \.keyword) { item in
                        GapItemRow(item: item)
                    }
                }
            }

            if !report.partial.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Partial matches")
                        .font(.subheadline.weight(.semibold))
                        .help("Some of this keyword's tokens appear in your persona's bullets, but not all. Refining a bullet to include the full phrase would improve your score.")

                    FlowTagsView(tags: report.partial.map(\.keyword))
                }
            }

            if !report.matched.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Matched")
                        .font(.subheadline.weight(.semibold))
                        .help("These job requirements are covered by your persona evidence.")

                    FlowTagsView(tags: report.matched.map(\.keyword))
                }
            }
        }
    }

    // MARK: - Empty state

    private func emptyStateView(message: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(message)
                .foregroundStyle(.secondary)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }
}

// MARK: - Gap item row

private struct GapItemRow: View {
    let item: GapReport.GapItem

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: item.isPartial ? "minus.circle" : "xmark.circle")
                .foregroundStyle(item.isPartial ? .orange : .red)
                .frame(width: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.keyword)
                    .font(.subheadline.weight(.medium))

                Text(suggestionText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var suggestionText: String {
        switch item.suggestedAction {
        case .addBullet(let prompt): return prompt
        case .refineBullet(let prompt): return prompt
        }
    }
}
