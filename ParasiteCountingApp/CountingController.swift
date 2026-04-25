import Foundation
import Combine

final class CountingController: ObservableObject {
    // 50 HPF fields numbered 1...50
    @Published private(set) var fields: [FieldCount] = (1...50).map { FieldCount(id: $0) }
    @Published private(set) var currentFieldIndex: Int = 1 // 1-based

    // Available parasites
    let parasites: [Parasite] = [
        Parasite(name: "Taenia spp. egg", type: .helminth),
        Parasite(name: "Ascaris lumbricoides", type: .helminth),
        Parasite(name: "Giardia lamblia cyst", type: .protozoa)
    ]

    // MARK: Navigation
    var countedFields: Int {
        fields.filter { !$0.counts.isEmpty }.count
    }

    func goPrevious() { currentFieldIndex = max(1, currentFieldIndex - 1) }
    func goNext() { currentFieldIndex = min(50, currentFieldIndex + 1) }

    // MARK: Counting
    func increment(_ parasite: Parasite) {
        updateCount(for: parasite, delta: +1)
    }

    func decrement(_ parasite: Parasite) {
        updateCount(for: parasite, delta: -1)
    }

    func countForCurrentField(_ parasite: Parasite) -> Int {
        let idx = currentFieldIndex - 1
        let pid = parasite.id
        return fields[idx].counts[pid] ?? 0
    }

    private func updateCount(for parasite: Parasite, delta: Int) {
        let idx = currentFieldIndex - 1
        var field = fields[idx]
        let pid = parasite.id
        let newValue = max(0, (field.counts[pid] ?? 0) + delta)
        field.counts[pid] = newValue
        fields[idx] = field
    }

    // MARK: Reporting
    struct ReportLine: Identifiable { let id = UUID(); let title: String; let value: String }

    func reportLines() -> [ReportLine] {
        var lines: [ReportLine] = []
        // Helminths: total number per coverslip
        for p in parasites.filter({ $0.type == .helminth }) {
            let total = fields.reduce(0) { $0 + ($1.counts[p.id] ?? 0) }
            lines.append(.init(title: p.name, value: "\(total) /coverslip"))
        }
        // Protozoa: average per 50 HPF (sum/50)
        for p in parasites.filter({ $0.type == .protozoa }) {
            let total = fields.reduce(0) { $0 + ($1.counts[p.id] ?? 0) }
            let average = Double(total) / 50.0
            lines.append(.init(title: p.name, value: String(format: "%.2f /50HPF", average)))
        }
        return lines
    }
}
