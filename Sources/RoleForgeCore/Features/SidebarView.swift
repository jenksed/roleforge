import SwiftUI

// Implements: V4B-F05
struct SidebarView: View {
    @Binding var selectedSection: AppSection
    @Binding var activeLanePersonaID: UUID?
    let personas: [Persona]
    let activeApplicationCount: Int
    let addPersona: () -> Void
    let addApplication: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            List(selection: $selectedSection) {
                Section("Work") {
                    Label(AppSection.dashboard.title, systemImage: AppSection.dashboard.systemImage)
                        .tag(AppSection.dashboard)

                    HStack {
                        Label(AppSection.queue.title, systemImage: AppSection.queue.systemImage)
                        Spacer()
                        if activeApplicationCount > 0 {
                            Text("\(activeApplicationCount)")
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.quaternary, in: Capsule())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tag(AppSection.queue)

                    Label(AppSection.applications.title, systemImage: AppSection.applications.systemImage)
                        .tag(AppSection.applications)
                }

                Section("Build") {
                    Label(AppSection.personas.title, systemImage: AppSection.personas.systemImage)
                        .tag(AppSection.personas)

                    Label(AppSection.templates.title, systemImage: AppSection.templates.systemImage)
                        .tag(AppSection.templates)

                    Label(AppSection.assets.title, systemImage: AppSection.assets.systemImage)
                        .tag(AppSection.assets)
                }

                Section("System") {
                    Label(AppSection.analytics.title, systemImage: AppSection.analytics.systemImage)
                        .tag(AppSection.analytics)

                    Label(AppSection.settings.title, systemImage: AppSection.settings.systemImage)
                        .tag(AppSection.settings)
                }

                Section("Quick Actions") {
                    Button("New Application", systemImage: "plus.app") {
                        addApplication()
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut("n", modifiers: .command)

                    Button("New Persona", systemImage: "plus.rectangle.on.folder") {
                        addPersona()
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                }
            }
            .listStyle(.sidebar)

            Divider()

            LanePicker(activeLanePersonaID: $activeLanePersonaID, personas: personas)
        }
    }
}

private struct LanePicker: View {
    @Binding var activeLanePersonaID: UUID?
    let personas: [Persona]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Lanes")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                    .help("Select a lane to filter Applications, Queue, and Assets to one persona. Affects all list views until you tap Show All.")
                Spacer()
                if activeLanePersonaID != nil {
                    Button("Show All") { activeLanePersonaID = nil }
                        .font(.caption)
                        .buttonStyle(.borderless)
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 4)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 1) {
                    if personas.isEmpty {
                        Text("No personas yet")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                    } else {
                        ForEach(personas) { persona in
                            LaneRow(
                                name: persona.name,
                                headline: persona.headline,
                                isActive: activeLanePersonaID == persona.id
                            ) {
                                activeLanePersonaID = activeLanePersonaID == persona.id ? nil : persona.id
                            }
                        }
                    }
                }
                .padding(.horizontal, 6)
            }
            .padding(.bottom, 10)
        }
    }
}

private struct LaneRow: View {
    let name: String
    let headline: String
    let isActive: Bool
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isActive ? "person.crop.circle.fill" : "person.crop.circle")
                .font(.title3)
                .foregroundStyle(isActive ? Color.accentColor : Color.secondary)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.callout.weight(isActive ? .semibold : .regular))
                    .foregroundStyle(isActive ? Color.primary : Color.primary.opacity(0.85))
                if headline.isEmpty == false {
                    Text(headline)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if isActive {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
            }
        }
        .contentShape(Rectangle())
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(isActive ? Color.accentColor.opacity(0.1) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 7))
        .onTapGesture { onTap() }
    }
}
