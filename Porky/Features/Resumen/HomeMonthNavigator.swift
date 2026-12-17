import SwiftUI

/// Navegador de mes del Home (flechas circulares glass). La flecha "siguiente"
/// no avanza más allá del mes actual.
struct HomeMonthNavigator: View {
    @Binding var month: Date
    private let calendar = Calendar.current

    private var isCurrentMonth: Bool {
        calendar.isDate(month, equalTo: .now, toGranularity: .month)
    }

    var body: some View {
        HStack {
            arrow("chevron.left", label: "Mes anterior") { shift(by: -1) }
            Spacer()
            Text(month, format: .dateTime.month(.wide).year())
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.label.opacity(0.75))
            Spacer()
            arrow("chevron.right", label: "Mes siguiente") { shift(by: 1) }
                .disabled(isCurrentMonth)
                .opacity(isCurrentMonth ? 0.35 : 1)
        }
    }

    private func arrow(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.label.opacity(0.7))
                .frame(width: 30, height: 30)
                .background(Theme.circleFill, in: Circle())
        }
        .buttonStyle(PressableScale(scale: 0.88))
        .accessibilityLabel(label)
    }

    private func shift(by months: Int) {
        if months > 0 && isCurrentMonth { return }
        if let next = calendar.date(byAdding: .month, value: months, to: month) { month = next }
    }
}
