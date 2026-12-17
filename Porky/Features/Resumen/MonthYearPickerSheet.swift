import SwiftUI
import SwiftData
import SharedKit

struct MonthYearPickerSheet: View {
    @Binding var month: Date
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    private let calendar = Calendar.current
    @State private var selMonth: Int
    @State private var selYear: Int
    @State private var yearRange: ClosedRange<Int>

    init(month: Binding<Date>) {
        self._month = month
        let c = Calendar.current
        let m = c.component(.month, from: month.wrappedValue)
        let y = c.component(.year, from: month.wrappedValue)
        _selMonth = State(initialValue: m)
        _selYear = State(initialValue: y)
        _yearRange = State(initialValue: y...y)
    }

    private static let monthNames: [String] = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        return f.standaloneMonthSymbols.map { $0.capitalized }
    }()

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 0) {
                Picker("Mes", selection: $selMonth) {
                    ForEach(1...12, id: \.self) { m in
                        Text(Self.monthNames[m - 1]).tag(m)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)

                Picker("Año", selection: $selYear) {
                    ForEach(Array(yearRange), id: \.self) { y in
                        Text(String(y)).tag(y)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
            }

            HStack {
                Button("Hoy") { commit(calendar.startOfMonth(for: .now)) }
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Button("Hecho") {
                    if let d = calendar.date(from: DateComponents(year: selYear, month: selMonth, day: 1)) {
                        commit(d)
                    }
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.green)
            }
            .padding(.horizontal, 4)
        }
        .padding(20)
        .presentationDetents([.height(300)])
        .presentationBackground(Theme.bg)
        .task { loadRange() }
    }

    private func loadRange() {
        var fd = FetchDescriptor<SharedKit.Transaction>(sortBy: [SortDescriptor(\.date, order: .forward)])
        fd.fetchLimit = 1
        let earliest = (try? context.fetch(fd))?.first?.date
        yearRange = MonthYearRange.years(earliest: earliest, selected: month, calendar: calendar)
    }

    private func commit(_ date: Date) {
        month = date
        dismiss()
    }
}
