import SwiftUI
import SharedKit

struct InsightsSection: View {
    let insights: [Insight]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(insights) { InsightRow(insight: $0) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct InsightRow: View {
    let insight: Insight

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 24)
            Text(insight.text)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .glassCard(cornerRadius: 14)
    }

    private var icon: String {
        switch insight.kind {
        case .totalComparison: return "arrow.up.arrow.down"
        case .categoryComparison: return "chart.pie"
        case .projection: return "chart.line.uptrend.xyaxis"
        case .budget: return insight.severity == .warning ? "exclamationmark.triangle" : "gauge.medium"
        }
    }

    private var color: Color {
        switch insight.severity {
        case .positive: return Theme.green
        case .info: return Theme.textSecondary
        case .warning: return Theme.amber
        }
    }
}
