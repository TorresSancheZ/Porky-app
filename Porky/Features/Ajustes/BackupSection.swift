import SwiftUI
import SharedKit

struct BackupSection: View {
    @Environment(\.modelContext) private var context

    @State private var exportDocument: BackupDocument?
    @State private var isExporting = false
    @State private var isImporting = false
    @State private var pendingImportURL: URL?
    @State private var showRestoreConfirm = false
    @State private var alert: BackupAlert?

    @AppStorage(AutoBackupKeys.folderName) private var autoFolder = ""
    @AppStorage(AutoBackupKeys.lastRunTS) private var autoLastRunTS = 0.0
    @AppStorage(AutoBackupKeys.lastError) private var autoError = ""

    private struct BackupAlert: Identifiable { let id = UUID(); let title: String; let message: String }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button { startExport() } label: {
                Label("Exportar copia", systemImage: "square.and.arrow.up")
                    .foregroundStyle(Theme.textPrimary)
            }
            .buttonStyle(.plain)
            Hairline()
            Button { isImporting = true } label: {
                Label("Restaurar copia", systemImage: "square.and.arrow.down")
                    .foregroundStyle(Theme.textPrimary)
            }
            .buttonStyle(.plain)
            Text("La copia guarda tus datos financieros (sin fotos de ticket). Restaurar reemplaza todo lo actual.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)

            Hairline()

            VStack(alignment: .leading, spacing: 12) {
                Toggle("Copia automática diaria", isOn: Binding(
                    get: { !autoFolder.isEmpty },
                    set: { on in
                        if on {
                            FolderPicker.present { url in AutoBackupService.enable(folderURL: url, context: context) }
                        } else {
                            AutoBackupService.disable()
                        }
                    }
                ))
                .tint(Theme.green)
                .foregroundStyle(Theme.textPrimary)

                if autoFolder.isEmpty {
                    Text("Elige una carpeta de iCloud Drive para que la copia sobreviva al borrado de la app.")
                        .font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                } else {
                    Text("Carpeta: \(autoFolder)")
                        .font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                    Text(autoLastRunTS == 0
                         ? "Aún no se ha hecho ninguna copia automática."
                         : "Última copia automática: \(Date(timeIntervalSinceReferenceDate: autoLastRunTS).formatted(date: .abbreviated, time: .shortened))")
                        .font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                }

                if !autoError.isEmpty {
                    Text(autoError).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.coral)
                    Button("Elegir carpeta de nuevo") {
                        FolderPicker.present { url in AutoBackupService.enable(folderURL: url, context: context) }
                    }
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.green)
                }
            }
        }
        .fileExporter(isPresented: $isExporting, document: exportDocument, contentType: .json,
                      defaultFilename: defaultFilename()) { result in
            switch result {
            case .success: alert = BackupAlert(title: "Listo", message: "Copia exportada correctamente.")
            case .failure: alert = BackupAlert(title: "Error", message: "No se pudo exportar la copia.")
            }
        }
        .fileImporter(isPresented: $isImporting, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url): pendingImportURL = url; showRestoreConfirm = true
            case .failure: alert = BackupAlert(title: "Error", message: "No se pudo abrir el fichero.")
            }
        }
        .confirmationDialog("¿Restaurar esta copia?", isPresented: $showRestoreConfirm, titleVisibility: .visible) {
            Button("Restaurar", role: .destructive) { performRestore() }
            Button("Cancelar", role: .cancel) { pendingImportURL = nil }
        } message: {
            Text("Esto reemplazará TODOS tus datos actuales por los de la copia. No se puede deshacer.")
        }
        .alert(alert?.title ?? "", isPresented: Binding(get: { alert != nil }, set: { if !$0 { alert = nil } }),
               presenting: alert) { _ in
            Button("OK", role: .cancel) {}
        } message: { a in Text(a.message) }
    }

    private func startExport() {
        do {
            exportDocument = BackupDocument(data: try BackupCodec.export(from: context))
            isExporting = true
        } catch {
            alert = BackupAlert(title: "Error", message: "No se pudo generar la copia.")
        }
    }

    private func performRestore() {
        guard let url = pendingImportURL else { return }
        pendingImportURL = nil
        do {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            try BackupCodec.restore(from: data, into: context)
            PorkyStore.markSeededOrRestored()
            alert = BackupAlert(title: "Listo", message: "Copia restaurada correctamente.")
        } catch {
            alert = BackupAlert(title: "Error", message: restoreMessage(for: error))
        }
    }

    private func restoreMessage(for error: Error) -> String {
        switch error {
        case BackupError.unsupportedVersion:
            return "Esta copia se creó con una versión más nueva de Porky."
        case BackupError.corruptData, BackupError.notAPorkyBackup:
            return "El fichero no es una copia de Porky válida."
        default:
            return "No se pudo restaurar la copia."
        }
    }

    private func defaultFilename() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return "Porky-backup-\(f.string(from: .now))"
    }
}
