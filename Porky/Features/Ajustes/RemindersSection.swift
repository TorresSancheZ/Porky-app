// Porky/Features/Ajustes/RemindersSection.swift
import SwiftUI

struct RemindersSection: View {
    @Environment(\.modelContext) private var context
    @AppStorage(ReminderKeys.enabled) private var enabled = false
    @AppStorage(ReminderKeys.hour) private var hour = 9
    @AppStorage(ReminderKeys.minute) private var minute = 0
    @State private var showDeniedAlert = false

    private var timeBinding: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now },
            set: { newDate in
                let c = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                hour = c.hour ?? 9
                minute = c.minute ?? 0
                Task { await RecurringNotificationScheduler.reconcile(context: context) }
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Recordar recurrentes", isOn: Binding(
                get: { enabled },
                set: { on in
                    if on {
                        Task {
                            let granted = await RecurringNotificationScheduler.requestPermissionAndEnable(context: context)
                            if !granted { showDeniedAlert = true }
                        }
                    } else {
                        Task { await RecurringNotificationScheduler.disable() }
                    }
                }
            ))
            .tint(Theme.green)
            .foregroundStyle(Theme.textPrimary)

            if enabled {
                DatePicker("Hora del aviso", selection: timeBinding, displayedComponents: .hourAndMinute)
                    .tint(Theme.green)
                    .foregroundStyle(Theme.textPrimary)
            }
            Text("Te avisa el día que vence un recurrente para que lo confirmes.")
                .font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
        }
        .task { await RecurringNotificationScheduler.refreshEnabledState() }
        .alert("Notificaciones desactivadas", isPresented: $showDeniedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Activa las notificaciones de Porky en Ajustes del iPhone para recibir los recordatorios.")
        }
    }
}
