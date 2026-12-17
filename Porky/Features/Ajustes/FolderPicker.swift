import UIKit
import UniformTypeIdentifiers

/// Presenta el selector de carpeta nativo (`UIDocumentPickerViewController`) de forma
/// imperativa desde el view controller visible. Se hace así —en vez de `.fileImporter`—
/// porque SwiftUI no presenta de forma fiable varios document pickers apilados en la
/// misma jerarquía (aquí conviven export/restaurar), y el nativo devuelve una URL de
/// carpeta con security scope, lista para hacer el bookmark.
@MainActor
enum FolderPicker {
    private final class Delegate: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if let url = urls.first { onPick(url) }
            FolderPicker.retained = nil
        }
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            FolderPicker.retained = nil
        }
    }

    // El picker solo mantiene una referencia débil a su delegate; hay que retenerlo aquí.
    private static var retained: Delegate?

    static func present(onPick: @escaping (URL) -> Void) {
        guard let top = topViewController() else { return }
        let delegate = Delegate(onPick: onPick)
        retained = delegate
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder], asCopy: false)
        picker.delegate = delegate
        picker.allowsMultipleSelection = false
        top.present(picker, animated: true)
    }

    private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .first { $0.activationState == .foregroundActive } as? UIWindowScene
        var top = scene?.keyWindow?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}
