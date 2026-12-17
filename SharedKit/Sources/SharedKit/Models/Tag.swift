import Foundation
import SwiftData

@Model
public final class Tag {
    public var id: UUID
    public var name: String
    public var colorHex: String
    @Relationship(deleteRule: .nullify)
    public var transactions: [Transaction] = []

    public init(id: UUID = UUID(), name: String, colorHex: String = "#F2A65A") {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
}
