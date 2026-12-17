import Foundation

public enum AutoBackupWriter {
    @discardableResult
    public static func write(_ data: Data, to directory: URL, for date: Date,
                             keeping: Int, calendar: Calendar = .current,
                             fileManager: FileManager = .default) throws -> URL {
        let fileURL = directory.appending(path: AutoBackupPolicy.autoBackupFilename(for: date, calendar: calendar))
        try data.write(to: fileURL, options: .atomic)
        let existing = (try? fileManager.contentsOfDirectory(atPath: directory.path)) ?? []
        for name in AutoBackupPolicy.filesToPrune(existing: existing, keeping: keeping) {
            try? fileManager.removeItem(at: directory.appending(path: name))
        }
        return fileURL
    }
}
