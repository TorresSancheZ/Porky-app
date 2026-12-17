import Testing
import Foundation
@testable import SharedKit

@Test func writeCreaFicheroYRotaConservando7SinTocarManuales() throws {
    let fm = FileManager.default
    let dir = fm.temporaryDirectory.appending(path: "autobackup-test-\(UUID().uuidString)")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? fm.removeItem(at: dir) }

    for day in 1...8 {   // 8 copias automáticas previas (07-01..07-08)
        let n = String(format: "Porky-backup-auto-2026-07-%02d.json", day)
        try Data("x".utf8).write(to: dir.appending(path: n))
    }
    try Data("m".utf8).write(to: dir.appending(path: "Porky-backup-2026-06-01.json")) // manual, no se toca

    var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "Europe/Madrid")!
    let today = ISO8601DateFormatter().date(from: "2026-07-09T10:00:00Z")!

    let written = try AutoBackupWriter.write(Data("nuevo".utf8), to: dir, for: today, keeping: 7, calendar: cal)

    #expect(written.lastPathComponent == "Porky-backup-auto-2026-07-09.json")
    #expect(fm.fileExists(atPath: written.path))
    let names = Set(try fm.contentsOfDirectory(atPath: dir.path))
    #expect(names.filter { $0.hasPrefix("Porky-backup-auto-") }.count == 7) // 8+1=9 → 7
    #expect(!names.contains("Porky-backup-auto-2026-07-01.json"))
    #expect(!names.contains("Porky-backup-auto-2026-07-02.json"))
    #expect(names.contains("Porky-backup-auto-2026-07-09.json"))
    #expect(names.contains("Porky-backup-2026-06-01.json"))
}
