import SwiftUI
import SharedKit

struct AmountKeypad: View {
    @Binding var input: AmountInput

    private let keys: [[String]] = [["1","2","3"],["4","5","6"],["7","8","9"],["C","0","⌫"]]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        Button { tap(key) } label: {
                            Text(key)
                                .font(.system(size: 22, weight: .medium))
                                .foregroundStyle(isDigit(key) ? Theme.textPrimary : Theme.textSecondary)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .background(Theme.glassFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(PressableScale(scale: 0.95))
                    }
                }
            }
        }
    }

    private func isDigit(_ key: String) -> Bool { Int(key) != nil }

    private func tap(_ key: String) {
        switch key {
        case "⌫": input.deleteLast()
        case "C": input.clear()
        default: if let digit = Int(key) { input.append(digit: digit) }
        }
    }
}
