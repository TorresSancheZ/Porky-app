import SwiftUI
import SharedKit

/// Cabecera de calendario: rejilla del mes completo. Sin dependencia de datos: recibe la actividad ya calculada.
struct CalendarHeader: View {
    @Binding var month: Date
    let activityByDay: [Date: DayActivity]
    let selectedDay: Date?
    let onSelectDay: (Date) -> Void

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 8) {
            MonthNavigator(month: $month)
            WeekdayHeaderRow()
            ForEach(Array(MonthGridLayout.weeks(forMonth: month, calendar: calendar).enumerated()), id: \.offset) { _, week in
                WeekRow(week: week, activityByDay: activityByDay, selectedDay: selectedDay, onSelectDay: onSelectDay)
            }
        }
        .contentShape(Rectangle())
        // minimumDistance 20 solo activa el gesto (deja pasar los taps de día);
        // el umbral real de swipe (50) lo decide CalendarSwipe.monthDelta.
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let delta = CalendarSwipe.monthDelta(dx: value.translation.width, dy: value.translation.height)
                    guard delta != 0,
                          let next = calendar.date(byAdding: .month, value: delta, to: month) else { return }
                    month = next
                }
        )
        .sensoryFeedback(.selection, trigger: selectedDay)
    }
}

private struct WeekdayHeaderRow: View {
    private let symbols = ["L", "M", "X", "J", "V", "S", "D"]
    var body: some View {
        HStack {
            ForEach(symbols, id: \.self) { s in
                Text(s).font(.caption2).foregroundStyle(Theme.textTertiary).frame(maxWidth: .infinity)
            }
        }
    }
}

private struct WeekRow: View {
    let week: [Date?]
    let activityByDay: [Date: DayActivity]
    let selectedDay: Date?
    let onSelectDay: (Date) -> Void
    private let calendar = Calendar.current

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(week.enumerated()), id: \.offset) { _, cell in
                if let day = cell {
                    DayCell(
                        day: day,
                        activity: activityByDay[calendar.startOfDay(for: day)],
                        isToday: calendar.isDateInToday(day),
                        isSelected: selectedDay.map { calendar.isDate($0, inSameDayAs: day) } ?? false
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { onSelectDay(calendar.startOfDay(for: day)) }
                    .frame(maxWidth: .infinity)
                } else {
                    Color.clear.frame(maxWidth: .infinity, minHeight: 44)
                }
            }
        }
    }
}

private struct DayCell: View {
    let day: Date
    let activity: DayActivity?
    let isToday: Bool
    let isSelected: Bool

    private var hasActivity: Bool { activity != nil }

    var body: some View {
        VStack(spacing: 3) {
            Text(day, format: .dateTime.day())
                .font(.callout)
                .fontWeight(hasActivity ? .semibold : .regular)
                .foregroundStyle(textColor)
                .frame(width: 32, height: 32)
                .background {
                    if isSelected {
                        Circle().fill(Theme.green)
                    } else if isToday {
                        Circle().stroke(Theme.green, lineWidth: 1.5)
                    }
                }
            DayDots(activity: activity)
                .frame(height: 6)
        }
        .frame(minHeight: 44)
    }

    private var textColor: Color {
        if isSelected { return Theme.bg }
        return hasActivity ? Theme.textPrimary : Theme.textTertiary
    }
}

private struct DayDots: View {
    let activity: DayActivity?

    var body: some View {
        HStack(spacing: 3) {
            if activity?.hasIncome == true {
                Circle().fill(Theme.green).frame(width: 5, height: 5)
            }
            if activity?.hasExpense == true {
                Circle().fill(Theme.coral).frame(width: 5, height: 5)
            }
        }
    }
}
