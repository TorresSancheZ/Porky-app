import Foundation
import SwiftData
import SharedKit
import CryptoKit

enum AutoBackupKeys {
    static let bookmark = "autoBackupBookmark"
    static let folderName = "autoBackupFolderName"
    static let lastRunTS = "autoBackupLastRunTS"
    static let lastHash = "autoBackupLastHash"
    static let lastError = "autoBackupLastError"
    static let keeping = 7
}

@MainActor
enum AutoBackupService {
    private static var isRunning = false
    private static var defaults: UserDefaults { .standard }

    static var isEnabled: Bool { defaults.data(forKey: AutoBackupKeys.bookmark) != nil }

    static func enable(folderURL: URL, context: ModelContext) {
        let didAccess = folderURL.startAccessingSecurityScopedResource()
        defer { if didAccess { folderURL.stopAccessingSecurityScopedResource() } }
        do {
            let bookmark = try folderURL.bookmarkData()
            defaults.set(bookmark, forKey: AutoBackupKeys.bookmark)
            defaults.set(folderURL.lastPathComponent, forKey: AutoBackupKeys.folderName)
            defaults.removeObject(forKey: AutoBackupKeys.lastRunTS)
            defaults.removeObject(forKey: AutoBackupKeys.lastHash)
            defaults.removeObject(forKey: AutoBackupKeys.lastError)
        } catch {
            defaults.set("No se pudo guardar la carpeta elegida.", forKey: AutoBackupKeys.lastError)
            return
        }
        runIfDue(context: context)
    }

    static func disable() {
        for k in [AutoBackupKeys.bookmark, AutoBackupKeys.folderName, AutoBackupKeys.lastRunTS,
                  AutoBackupKeys.lastHash, AutoBackupKeys.lastError] {
            defaults.removeObject(forKey: k)
        }
    }

    static func runIfDue(context: ModelContext, now: Date = .now) {
        guard isEnabled, !isRunning else { return }
        guard AutoBackupPolicy.shouldRun(lastRun: storedLastRun, now: now) else { return }
        isRunning = true
        defer { isRunning = false }
        do {
            let folder = try resolveFolder()
            let didAccess = folder.startAccessingSecurityScopedResource()
            defer { if didAccess { folder.stopAccessingSecurityScopedResource() } }

            let data = try BackupCodec.export(from: context)
            let hash = sha256Hex(data)
            if hash == defaults.string(forKey: AutoBackupKeys.lastHash) {
                setLastRun(now)
                defaults.removeObject(forKey: AutoBackupKeys.lastError)
                return
            }
            try AutoBackupWriter.write(data, to: folder, for: now, keeping: AutoBackupKeys.keeping)
            setLastRun(now)
            defaults.set(hash, forKey: AutoBackupKeys.lastHash)
            defaults.removeObject(forKey: AutoBackupKeys.lastError)
        } catch {
            defaults.set("No se pudo guardar la copia automática. Vuelve a elegir la carpeta.",
                         forKey: AutoBackupKeys.lastError)
        }
    }

    private static var storedLastRun: Date? {
        let ts = defaults.double(forKey: AutoBackupKeys.lastRunTS)
        return ts == 0 ? nil : Date(timeIntervalSinceReferenceDate: ts)
    }
    private static func setLastRun(_ date: Date) {
        defaults.set(date.timeIntervalSinceReferenceDate, forKey: AutoBackupKeys.lastRunTS)
    }
    private static func resolveFolder() throws -> URL {
        guard let data = defaults.data(forKey: AutoBackupKeys.bookmark) else { throw CocoaError(.fileNoSuchFile) }
        var stale = false
        let url = try URL(resolvingBookmarkData: data, bookmarkDataIsStale: &stale)
        if stale {
            let didAccess = url.startAccessingSecurityScopedResource()
            defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
            if let fresh = try? url.bookmarkData() { defaults.set(fresh, forKey: AutoBackupKeys.bookmark) }
        }
        return url
    }
    private static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
