import SwiftUI

struct BulletMatchRow: View {
    let match: AIWorkspace.BulletMatch

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(match.bullet.text)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(match.scoreLabel)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.quaternary, in: Capsule())
            }

            if match.bullet.tags.isEmpty == false {
                FlowTagsView(tags: match.bullet.tags)
            }
        }
        .padding(12)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
    }
}
