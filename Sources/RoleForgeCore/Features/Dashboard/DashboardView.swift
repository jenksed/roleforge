import SwiftUI

struct DashboardView: View {
    @Bindable var store: AppStore
    let addPersona: () -> Void
    let addApplication: () -> Void

    var body: some View {
        ScrollView {
            if store.personas.isEmpty && store.applications.isEmpty {
                EmptyDashboardView(
                    addPersona: addPersona,
                    addApplication: addApplication
                )
                .padding(24)
            } else {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Overview")
                        .font(.largeTitle.bold())

                    HStack(spacing: 16) {
                        MetricCard(title: "Personas", value: "\(store.personas.count)", accent: .blue)
                        MetricCard(title: "Applications", value: "\(store.applications.count)", accent: .green)
                        MetricCard(
                            title: "Active Pipelines",
                            value: "\(store.applications.filter { $0.status != .closed }.count)",
                            accent: .orange
                        )
                    }

                    if !store.hasSeenWorkflowGuide {
                        WorkflowGuideCard {
                            store.hasSeenWorkflowGuide = true
                        }
                    }

                    let recs = store.recommendations
                    if !recs.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recommendations")
                                .font(.title2.weight(.semibold))

                            ForEach(recs.prefix(5)) { rec in
                                RecommendationCard(recommendation: rec) {
                                    store.selectedApplicationID = rec.applicationID
                                    store.selectedSection = .applications
                                } onDismiss: {
                                    store.dismissRecommendation(rec)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Priority Queue")
                            .font(.title2.weight(.semibold))

                        if store.applications.isEmpty {
                            ContentUnavailableView(
                                "No Applications Yet",
                                systemImage: "briefcase",
                                description: Text("Create your first application after you set up a persona and import a job link or description.")
                            )
                        } else {
                            ForEach(store.applications.filter { !$0.isArchived }.prefix(4)) { application in
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(application.title)
                                            .font(.headline)
                                        Text(application.company)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    Text(application.status.title)
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(.quaternary, in: Capsule())
                                }
                                .padding()
                                .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
                            }
                        }
                    }
                }
                .padding(24)
            }
        }
    }
}

private struct WorkflowGuideCard: View {
    let onDismiss: () -> Void

    private let steps: [(icon: String, title: String, detail: String)] = [
        ("person.3.sequence", "Persona", "Your career lane. Stores bullets, keywords, and resume files that ground every AI output."),
        ("briefcase", "Application", "A job you're tracking. Link to a persona to unlock fit scoring, gap analysis, and drafting."),
        ("doc.text", "Template", "Reusable cover letter tone and notes tied to a persona lane. Apply to an application in one tap."),
        ("sparkles", "AI Draft", "Cover letters and resume reviews grounded in your persona's evidence — not generic text."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("How RoleForge works")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button("Got it") { onDismiss() }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }

            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 0) {
                        VStack(alignment: .center, spacing: 6) {
                            Image(systemName: step.icon)
                                .font(.title3)
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 36, height: 36)
                                .background(Color.accentColor.opacity(0.1), in: Circle())
                            Text(step.title)
                                .font(.caption.weight(.semibold))
                            Text(step.detail)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)

                        if index < steps.count - 1 {
                            Image(systemName: "arrow.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                                .padding(.top, 10)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.quaternary, lineWidth: 1))
    }
}

private struct RecommendationCard: View {
    let recommendation: Recommendation
    let onNavigate: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: recommendation.reason.systemImage)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 24)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.reason.title)
                    .font(.subheadline.weight(.semibold))
                Text("\(recommendation.applicationTitle) · \(recommendation.applicationCompany)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(recommendation.reason.explanation)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            VStack(spacing: 6) {
                Button("View") { onNavigate() }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                Button("Dismiss") { onDismiss() }
                    .buttonStyle(.borderless)
                    .controlSize(.small)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
    }

    private var iconColor: Color {
        switch recommendation.reason {
        case .highFitInactive: return .green
        case .staleApplication: return .orange
        case .pendingStep: return .blue
        }
    }
}

private struct EmptyDashboardView: View {
    let addPersona: () -> Void
    let addApplication: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Start Your Application Workspace")
                    .font(.largeTitle.bold())
                Text("Begin with a persona, then import or create an application so RoleForge has the context it needs for drafting, review, attachments, and tracking.")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 14) {
                OnboardingStep(
                    number: "1",
                    title: "Create a persona",
                    detail: "Add the professional lane you are applying under and import a resume when you have one ready."
                )
                OnboardingStep(
                    number: "2",
                    title: "Create or import an application",
                    detail: "Add the company, role, and job description or use Import from URL for supported postings."
                )
                OnboardingStep(
                    number: "3",
                    title: "Draft and organize",
                    detail: "Apply templates, generate materials, and keep job-specific attachments and notes in one place."
                )
            }

            HStack {
                Button("Create Persona", systemImage: "person.crop.circle.badge.plus") {
                    addPersona()
                }
                .buttonStyle(.borderedProminent)

                Button("Create Application", systemImage: "plus.app") {
                    addApplication()
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct OnboardingStep: View {
    let number: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline.weight(.bold))
                .frame(width: 28, height: 28)
                .background(.quaternary, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Capsule()
                .fill(accent.gradient)
                .frame(width: 72, height: 8)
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

struct DashboardDetailView: View {
    let store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("RoleForge")
                .font(.system(size: 34, weight: .bold, design: .rounded))
            Text("Persona-first application tracking with a local-first AI seam.")
                .foregroundStyle(.secondary)

            Divider()

            LabeledContent("Current backend", value: store.aiWorkspace.backend.title)
            LabeledContent("Top persona", value: store.personas.first?.name ?? "None")
            LabeledContent("Most recent application", value: store.applications.first?.company ?? "None")

            Spacer()
        }
        .padding(24)
    }
}
