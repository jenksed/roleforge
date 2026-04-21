import SwiftUI

// Implements: V4B-F13
struct StatusPickerPopover: View {
    let currentStatus: ApplicationStatus
    let onSelect: (ApplicationStatus) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Change Status")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.top, 10)

            Divider()

            ForEach(ApplicationStatus.allCases) { status in
                Button {
                    onSelect(status)
                } label: {
                    HStack {
                        Text(status.title)
                            .font(.callout)
                        Spacer()
                        if status == currentStatus {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 8)
        .frame(minWidth: 180)
    }
}

struct QuickNotePopover: View {
    @Binding var text: String
    let onAppend: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Add Note")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            TextEditor(text: $text)
                .frame(width: 240, height: 80)
                .font(.callout)
                .focused($isFocused)

            HStack {
                Spacer()
                Button("Append") { onAppend() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(12)
        .onAppear { isFocused = true }
    }
}
