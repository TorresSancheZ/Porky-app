import Testing
import Foundation
@testable import SharedKit

private func madrid() -> Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "Europe/Madrid")!
    return c
}
private func date(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }

@Test func shouldRunNilLastRunEsTrue() {
    #expect(AutoBackupPolicy.shouldRun(lastRun: nil, now: date("2026-07-07T10:00:00Z"), calendar: madrid()))
}

@Test func shouldRunMismoDiaEsFalse() {
    // 06:00Z=08:00 y 20:00Z=22:00, ambos 7 jul en Madrid
    #expect(AutoBackupPolicy.shouldRun(lastRun: date("2026-07-07T06:00:00Z"),
                                       now: date("2026-07-07T20:00:00Z"), calendar: madrid()) == false)
}

@Test func shouldRunDiaAnteriorEsTrue() {
    #expect(AutoBackupPolicy.shouldRun(lastRun: date("2026-07-06T08:00:00Z"),
                                       now: date("2026-07-07T08:00:00Z"), calendar: madrid()))
}

@Test func autoBackupFilenameFormatoEstable() {
    #expect(AutoBackupPolicy.autoBackupFilename(for: date("2026-07-07T10:00:00Z"), calendar: madrid())
            == "Porky-backup-auto-2026-07-07.json")
}

@Test func filesToPruneConservaLas7MasRecientes() {
    let names = (1...9).map { String(format: "Porky-backup-auto-2026-07-%02d.json", $0) }
    #expect(Set(AutoBackupPolicy.filesToPrune(existing: names, keeping: 7))
            == ["Porky-backup-auto-2026-07-01.json", "Porky-backup-auto-2026-07-02.json"])
}

@Test func filesToPruneIgnoraNombresNoAuto() {
    let names = ["Porky-backup-2026-07-01.json", "otro.txt", "Porky-backup-auto-2026-07-05.json"]
    #expect(AutoBackupPolicy.filesToPrune(existing: names, keeping: 7).isEmpty)
}

@Test func filesToPruneMenosQueTopeDevuelveVacio() {
    #expect(AutoBackupPolicy.filesToPrune(existing: ["Porky-backup-auto-2026-07-01.json"], keeping: 7).isEmpty)
}

@Test func filesToPruneKeepingNegativoNoBorraNada() {
    let names = (1...9).map { String(format: "Porky-backup-auto-2026-07-%02d.json", $0) }
    #expect(AutoBackupPolicy.filesToPrune(existing: names, keeping: -1).isEmpty)
}
