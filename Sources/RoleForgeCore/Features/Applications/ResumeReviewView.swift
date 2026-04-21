import SwiftUI

struct ResumeReviewView: View {
    let review: GroundedReview
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Match Score")
                    .font(.headline)
                Spacer()
                Text("\(review.score)%")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor)
            }
            .padding()
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Gap Analysis")
                    .font(.title3.bold())
                
                ForEach(review.gaps, id: \.requirement) { gap in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: icon(for: gap.status))
                                .foregroundStyle(color(for: gap.status))
                            Text(gap.requirement)
                                .font(.subheadline.bold())
                            Spacer()
                            Text(label(for: gap.status))
                                .font(.caption2.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(color(for: gap.status).opacity(0.2), in: Capsule())
                        }
                        
                        if let evidence = gap.evidence, evidence != "None" {
                            Text(evidence)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.leading, 24)
                        }
                    }
                    .padding(10)
                    .background(.background.tertiary, in: RoundedRectangle(cornerRadius: 8))
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Strategic Advice")
                    .font(.subheadline.bold())
                Text(review.recommendation)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.purple.opacity(0.2)))
        }
    }
    
    private var scoreColor: Color {
        if review.score > 80 { return .green }
        if review.score > 50 { return .orange }
        return .red
    }
    
    private func label(for status: String) -> String {
        status.lowercased() == "missing" ? "Known Gap" : status
    }

    private func icon(for status: String) -> String {
        switch status.lowercased() {
        case "met": return "checkmark.circle.fill"
        case "partial": return "exclamationmark.circle.fill"
        default: return "xmark.circle.fill"
        }
    }
    
    private func color(for status: String) -> Color {
        switch status.lowercased() {
        case "met": return .green
        case "partial": return .orange
        default: return .red
        }
    }
}
