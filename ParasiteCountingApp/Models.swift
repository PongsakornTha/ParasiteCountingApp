import Foundation

enum ParasiteType: String, Codable, CaseIterable, Identifiable {
    case helminth
    case protozoa
    var id: String { rawValue }
}

struct Parasite: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let type: ParasiteType

    init(id: UUID = UUID(), name: String, type: ParasiteType) {
        self.id = id
        self.name = name
        self.type = type
    }
}

struct FieldCount: Identifiable, Codable, Hashable {
    let id: Int            // 1...50 field index
    var counts: [UUID: Int] // parasite.id -> count in this field

    init(id: Int, counts: [UUID: Int] = [:]) {
        self.id = id
        self.counts = counts
    }
}

extension Array where Element == FieldCount {
    subscript(fieldIndex index: Int) -> FieldCount? {
        return self.first(where: { $0.id == index })
    }
}
