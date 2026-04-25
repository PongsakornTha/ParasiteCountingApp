import AVFoundation
import Combine
import Foundation
import SwiftUI
//import Speech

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
    
    // Sound players for increment/decrement
    private var incrementPlayer: AVAudioPlayer?
    private var decrementPlayer: AVAudioPlayer?

    init() {
        // Seed with mock data
        self.sessions = [
            CountSession(date: .now.addingTimeInterval(-3600), count: 42, note: "Sample A"),
            CountSession(date: .now.addingTimeInterval(-7200), count: 17, note: "Sample B"),
            CountSession(date: .now.addingTimeInterval(-14400), count: 63, note: "Sample C")
        ].sorted { $0.date > $1.date }
        
        setupSounds()
    }
    
    private func setupSounds() {
        // Use system sounds - you can replace these with custom sound files
        // For now, we'll create the players and use them with AudioServicesPlaySystemSound
        // or we can use AVAudioPlayer with custom sounds
    }
    
    func playIncrementSound() {
        guard soundEnabled else { return }
        // Play a short "tick up" sound (using system sound ID 1104)
        AudioServicesPlaySystemSound(1104)
    }
    
    func playDecrementSound() {
        guard soundEnabled else { return }
        // Play a short "tick down" sound (using system sound ID 1105)
        AudioServicesPlaySystemSound(1105)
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

