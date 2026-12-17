import SwiftUI
import Charts
import SharedKit

struct DailyBarChart: View {
    let daily: [DailyAmount]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Gasto diario").font(.headline).padding(.horizontal)

            if daily.isEmpty {
                Text("Sin datos este mes")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                Chart(daily) { item in
                    BarMark(
                        x: .value("Día", item.day, unit: .day),
                        y: .value("Gasto", (item.expense as NSDecimalNumber).doubleValue)
                    )
                    .foregroundStyle(Color.red.gradient)
                }
                .frame(height: 180)
                .padding(.horizontal)
            }
        }
    }
}
