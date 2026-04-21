import SwiftUI

struct PlaceholderFeatureView: View {
    let section: AppSection

    var body: some View {
        ContentUnavailableView(
            section.title,
            systemImage: section.systemImage,
            description: Text("This feature area is scaffolded and ready for implementation.")
        )
    }
}

struct PlaceholderFeatureDetailView: View {
    let section: AppSection

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(section.title)
                .font(.largeTitle.bold())
            Text("Milestone 1 covers the app shell, Personas, Applications, and AI boundaries. This section is intentionally left as a placeholder.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(24)
    }
}
