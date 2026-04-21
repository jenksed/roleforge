import SwiftUI

struct BulletSearchFormSection: View {
    let application: ApplicationRecord
    let persona: Persona?
    @Bindable var viewModel: ApplicationDetailViewModel
    @Bindable var aiWorkspace: AIWorkspace

    private var defaultBulletQuery: String {
        let keywordText = application.extractedKeywords.joined(separator: " ")
        return [application.title, keywordText, application.jobDescription]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    private var bulletQuery: String {
        viewModel.bulletSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        Section("Relevant Bullets") {
            if let persona {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Search this persona's bullet bank against the role, job description, or a narrower query.")
                        .foregroundStyle(.secondary)

                    TextField("Search bullets semantically", text: $viewModel.bulletSearchQuery)

                    HStack {
                        Button("Use Job Description") {
                            viewModel.bulletSearchQuery = defaultBulletQuery
                        }
                        .disabled(defaultBulletQuery.isEmpty)

                        Spacer()

                        Button("Find Matches", systemImage: "magnifyingglass") {
                            Task {
                                viewModel.bulletMatches = await viewModel.searchBullets(
                                    query: bulletQuery,
                                    persona: persona,
                                    using: aiWorkspace
                                )
                            }
                        }
                        .disabled(viewModel.bulletSearchState.isRunning || bulletQuery.isEmpty || persona.bullets.isEmpty)
                    }

                    AsyncFeedbackView(state: viewModel.bulletSearchState)

                    if persona.bullets.isEmpty {
                        Text("This persona has no bullets yet.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if viewModel.bulletSearchState.isRunning {
                        ProgressView("Scoring bullets…")
                    } else if bulletQuery.isEmpty {
                        Text("Enter a query or pull in the current job description to rank relevant bullets.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if viewModel.bulletMatches.isEmpty {
                        Text("No strong matches found for the current query.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(viewModel.bulletMatches) { match in
                                BulletMatchRow(match: match)
                            }
                        }
                    }
                }
            } else {
                Text("Select a persona before searching bullets.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
