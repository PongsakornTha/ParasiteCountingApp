import Combine
import Foundation
import SwiftUI

// Simple model representing a counting session
struct CountSession: Identifiable, Hashable {
    let id: UUID
    var date: Date
    var count: Int
    var note: String?

    init(id: UUID = UUID(), date: Date = .now, count: Int, note: String? = nil) {
        self.id = id
        self.date = date
        self.count = count
        self.note = note
    }
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published private(set) var sessions: [CountSession] = []
    @Published var isAnalyzing: Bool = false
    @Published var lastError: String?
    @Published var hapticsEnabled: Bool = true
    @Published var soundEnabled: Bool = true

    init() {
        // Seed with mock data
        self.sessions = [
            CountSession(date: .now.addingTimeInterval(-3600), count: 42, note: "Sample A"),
            CountSession(date: .now.addingTimeInterval(-7200), count: 17, note: "Sample B"),
            CountSession(date: .now.addingTimeInterval(-14400), count: 63, note: "Sample C")
        ].sorted { $0.date > $1.date }
    }

    func addSession(count: Int, note: String? = nil) {
        sessions.insert(CountSession(count: count, note: note), at: 0)
    }

    func deleteSessions(at offsets: IndexSet) {
        sessions.remove(atOffsets: offsets)
    }

    func analyzeImageAndCreateSession() async {
        guard !isAnalyzing else { return }
        isAnalyzing = true
        defer { isAnalyzing = false }

        do {
            // Simulate async work with a delay
            try await Task.sleep(nanoseconds: 1_200_000_000)
            // Produce a pseudo-random count for demo purposes
            let estimated = Int.random(in: 10...120)
            addSession(count: estimated, note: "Auto-estimated")
        } catch {
            lastError = error.localizedDescription
        }
    }
}

