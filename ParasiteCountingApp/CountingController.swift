import AVFoundation
import Foundation
import Combine
import UIKit

final class CountingController: ObservableObject {
    // 50 HPF fields numbered 1...50
    @Published private(set) var fields: [FieldCount] = (1...50).map { FieldCount(id: $0) }
    @Published private(set) var currentFieldIndex: Int = 1 // 1-based
    @Published var soundEnabled: Bool = true
    @Published var soundVolume: Float = 1.0 // 0.0 to 1.0

    // Available parasites - now mutable
    @Published var parasites: [Parasite] = [
        Parasite(name: "Taenia spp. egg", type: .helminth),
        Parasite(name: "Ascaris lumbricoides", type: .helminth),
        Parasite(name: "Giardia lamblia cyst", type: .protozoa)
    ]
    
    // Track which type of parasite to add
    @Published var parasiteTypeToAdd: ParasiteType? = nil
    
    // Audio players for custom sounds
    private var incrementPlayer: AVAudioPlayer?
    private var decrementPlayer: AVAudioPlayer?
    
    init() {
        configureAudioSession()
        setupAudioPlayers()
    }
    
    private func configureAudioSession() {
        do {
            // Configure audio session to play sound even when silent switch is on
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }
    
    private func setupAudioPlayers() {
        // Create short beep sounds programmatically
        // For increment: higher pitch
        if let incrementURL = createBeepSound(frequency: 800, duration: 0.1) {
            do {
                incrementPlayer = try AVAudioPlayer(contentsOf: incrementURL)
                incrementPlayer?.volume = soundVolume
                incrementPlayer?.prepareToPlay()
            } catch {
                print("Failed to create increment player: \(error)")
            }
        }
        
        // For decrement: lower pitch
        if let decrementURL = createBeepSound(frequency: 400, duration: 0.1) {
            do {
                decrementPlayer = try AVAudioPlayer(contentsOf: decrementURL)
                decrementPlayer?.volume = soundVolume
                decrementPlayer?.prepareToPlay()
            } catch {
                print("Failed to create decrement player: \(error)")
            }
        }
    }
    
    private func createBeepSound(frequency: Double, duration: Double) -> URL? {
        let sampleRate = 44100.0
        let amplitude = 0.8
        let samples = Int(sampleRate * duration)
        
        var audioData = Data()
        
        for i in 0..<samples {
            let time = Double(i) / sampleRate
            let value = sin(2.0 * .pi * frequency * time) * amplitude
            var sample = Int16(value * 32767.0)
            audioData.append(Data(bytes: &sample, count: 2))
        }
        
        // Create WAV file
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("beep_\(Int(frequency)).wav")
        
        // WAV header
        var header = Data()
        // RIFF chunk
        header.append("RIFF".data(using: .ascii)!)
        var fileSize = UInt32(36 + audioData.count).littleEndian
        header.append(Data(bytes: &fileSize, count: 4))
        header.append("WAVE".data(using: .ascii)!)
        
        // fmt chunk
        header.append("fmt ".data(using: .ascii)!)
        var fmtSize = UInt32(16).littleEndian
        header.append(Data(bytes: &fmtSize, count: 4))
        var audioFormat = UInt16(1).littleEndian // PCM
        header.append(Data(bytes: &audioFormat, count: 2))
        var numChannels = UInt16(1).littleEndian // Mono
        header.append(Data(bytes: &numChannels, count: 2))
        var sampleRateValue = UInt32(sampleRate).littleEndian
        header.append(Data(bytes: &sampleRateValue, count: 4))
        var byteRate = UInt32(sampleRate * 2).littleEndian
        header.append(Data(bytes: &byteRate, count: 4))
        var blockAlign = UInt16(2).littleEndian
        header.append(Data(bytes: &blockAlign, count: 2))
        var bitsPerSample = UInt16(16).littleEndian
        header.append(Data(bytes: &bitsPerSample, count: 2))
        
        // data chunk
        header.append("data".data(using: .ascii)!)
        var dataSize = UInt32(audioData.count).littleEndian
        header.append(Data(bytes: &dataSize, count: 4))
        
        // Write file
        let wavData = header + audioData
        do {
            try wavData.write(to: fileURL)
            return fileURL
        } catch {
            print("Failed to write WAV file: \(error)")
            return nil
        }
    }

    // MARK: Navigation
    var countedFields: Int {
        fields.filter { !$0.counts.isEmpty }.count
    }

    func goPrevious() { currentFieldIndex = max(1, currentFieldIndex - 1) }
    func goNext() { currentFieldIndex = min(50, currentFieldIndex + 1) }
    func jumpToField(_ fieldNumber: Int) {
        currentFieldIndex = min(max(1, fieldNumber), 50)
    }
    
    // MARK: Parasite Management
    func addParasite(name: String) {
        guard let type = parasiteTypeToAdd else { return }
        let newParasite = Parasite(name: name, type: type)
        parasites.append(newParasite)
    }
    
    func removeParasite(_ parasite: Parasite) {
        parasites.removeAll { $0.id == parasite.id }
        // Also remove all counts for this parasite from all fields
        for i in 0..<fields.count {
            fields[i].counts.removeValue(forKey: parasite.id)
        }
    }
    
    func setParasiteTypeToAdd(_ type: ParasiteType) {
        parasiteTypeToAdd = type
    }

    // MARK: Counting
    func increment(_ parasite: Parasite) {
        updateCount(for: parasite, delta: +1)
        playIncrementSound()
    }

    func decrement(_ parasite: Parasite) {
        updateCount(for: parasite, delta: -1)
        playDecrementSound()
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
    
    // MARK: Sound Effects
    private func playIncrementSound() {
        guard soundEnabled else { return }
        incrementPlayer?.volume = soundVolume
        incrementPlayer?.play()
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred(intensity: 0.8)
    }
    
    private func playDecrementSound() {
        guard soundEnabled else { return }
        decrementPlayer?.volume = soundVolume
        decrementPlayer?.play()
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred(intensity: 0.8)
    }
    
    // Public method to adjust volume
    func setSoundVolume(_ volume: Float) {
        soundVolume = min(max(volume, 0.0), 1.0)
        incrementPlayer?.volume = soundVolume
        decrementPlayer?.volume = soundVolume
    }
}
