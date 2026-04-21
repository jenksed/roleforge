import SwiftUI

enum AsyncOperationState: Equatable {
    case idle
    case running(message: String)
    case succeeded(message: String)
    case failed(message: String)

    var isRunning: Bool {
        if case .running = self { return true }
        return false
    }
}

struct AsyncFeedbackView: View {
    let state: AsyncOperationState

    var body: some View {
        switch state {
        case .idle:
            EmptyView()
        case .running(let message):
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        case .succeeded(let message):
            Label(message, systemImage: "checkmark.circle.fill")
                .font(.caption)
                .foregroundStyle(.green)
        case .failed(let message):
            Label(message, systemImage: "exclamationmark.circle")
                .font(.caption)
                .foregroundStyle(.red)
        }
    }
}
