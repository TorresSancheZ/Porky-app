import SwiftUI

struct MonthNavigator: View {
    @Binding var month: Date
    @State private var showingPicker = false
    private let calendar = Calendar.current

    var body: some View {
        HStack {
            arrow("chevron.left") { shift(by: -1) }
            Spacer()
            Button { showingPicker = true } label: {
                Text(month, format: .dateTime.month(.wide).year())
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressableScale(scale: 0.96))
            Spacer()
            arrow("chevron.right") { shift(by: 1) }
        }
        .padding(.horizontal)
        .sheet(isPresented: $showingPicker) {
            MonthYearPickerSheet(month: $month)
        }
    }

    private func arrow(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 30, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableScale(scale: 0.88))
    }

    private func shift(by months: Int) {
        if let next = calendar.date(byAdding: .month, value: months, to: month) {
            month = next
        }
    }
}
