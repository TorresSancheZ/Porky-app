import os

public enum PorkySignpost {
    public static let log = OSLog(subsystem: "com.ivan.porky", category: "perf")
    public static let signposter = OSSignposter(logHandle: log)

    /// Envuelve `body` en un intervalo de signpost con `name` para verlo en Instruments.
    @discardableResult
    public static func measure<T>(_ name: StaticString, _ body: () -> T) -> T {
        let id = signposter.makeSignpostID()
        let state = signposter.beginInterval(name, id: id)
        defer { signposter.endInterval(name, state) }
        return body()
    }
}
