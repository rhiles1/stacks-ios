import Foundation
import AVFoundation
import Combine

/// Procedurally-synthesized audio: short SFX for placing/perfect/miss plus a
/// gentle looping music bed. No audio asset files required.
@MainActor
final class AudioManager: ObservableObject {
    static let shared = AudioManager()

    @Published var isMuted: Bool = UserDefaults.standard.bool(forKey: "muted") {
        didSet {
            UserDefaults.standard.set(isMuted, forKey: "muted")
            musicPlayer.volume = isMuted ? 0 : musicVolume
        }
    }

    private let engine = AVAudioEngine()
    private let sfxPool: [AVAudioPlayerNode]
    private let musicPlayer = AVAudioPlayerNode()
    private var nextSFX = 0
    private let sampleRate = 44_100.0
    private let format: AVAudioFormat
    private let musicVolume: Float = 0.18

    // Cached buffers
    private var placeBuffer: AVAudioPCMBuffer?
    private var gameOverBuffer: AVAudioPCMBuffer?
    private var perfectBuffers: [AVAudioPCMBuffer] = []
    private var musicBuffer: AVAudioPCMBuffer?
    private var started = false

    /// C major pentatonic, ascending across two-plus octaves (semitone offsets from C5).
    private let pentatonic: [Double] = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28, 31, 33, 36]
    private let baseC5 = 523.25

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        sfxPool = (0..<6).map { _ in AVAudioPlayerNode() }
        configureSession()
        buildGraph()
        prerender()
    }

    // MARK: - Setup

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func buildGraph() {
        for node in sfxPool {
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
        }
        engine.attach(musicPlayer)
        engine.connect(musicPlayer, to: engine.mainMixerNode, format: format)
        engine.prepare()
        do {
            try engine.start()
            sfxPool.forEach { $0.play() }
            musicPlayer.play()
            started = true
        } catch {
            started = false
        }
    }

    private func prerender() {
        placeBuffer = makeTone(frequencies: [196, 392], duration: 0.12,
                               attack: 0.004, decay: 22, volume: 0.5)
        gameOverBuffer = makeSequence(notes: [(330, 0.0), (247, 0.12), (165, 0.26)],
                                      noteDuration: 0.5, decay: 7, volume: 0.45)
        perfectBuffers = pentatonic.map { semitone in
            let freq = baseC5 * pow(2.0, semitone / 12.0)
            return makeTone(frequencies: [freq, freq * 2], duration: 0.45,
                            attack: 0.003, decay: 11, volume: 0.45, harmonicMix: 0.25)
        }
        musicBuffer = makeMusicLoop()
        if let music = musicBuffer {
            musicPlayer.volume = isMuted ? 0 : musicVolume
            musicPlayer.scheduleBuffer(music, at: nil, options: .loops, completionHandler: nil)
        }
    }

    // MARK: - Public API

    func playPlace() { play(placeBuffer) }

    /// `streak` is the number of consecutive perfects (1-based).
    func playPerfect(streak: Int) {
        guard !perfectBuffers.isEmpty else { return }
        let idx = min(streak - 1, perfectBuffers.count - 1)
        play(perfectBuffers[max(0, idx)])
    }

    func playGameOver() { play(gameOverBuffer) }

    func toggleMute() { isMuted.toggle() }

    // MARK: - Playback

    private func play(_ buffer: AVAudioPCMBuffer?) {
        guard started, !isMuted, let buffer else { return }
        let node = sfxPool[nextSFX]
        nextSFX = (nextSFX + 1) % sfxPool.count
        node.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
    }

    // MARK: - Synthesis

    /// A decaying tone built from one or more summed sine partials.
    private func makeTone(frequencies: [Double], duration: Double,
                          attack: Double, decay: Double, volume: Float,
                          harmonicMix: Double = 0.4) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let samples = buffer.floatChannelData![0]
        let twoPi = 2.0 * Double.pi
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let envAttack = min(1.0, t / max(attack, 0.0001))
            let envDecay = exp(-t * decay)
            var value = 0.0
            for (j, f) in frequencies.enumerated() {
                let weight = j == 0 ? 1.0 : harmonicMix / Double(j)
                value += weight * sin(twoPi * f * t)
            }
            samples[i] = Float(value * envAttack * envDecay) * volume
        }
        return buffer
    }

    /// A short melodic sequence packed into one buffer (used for the game-over sting).
    private func makeSequence(notes: [(freq: Double, start: Double)],
                              noteDuration: Double, decay: Double, volume: Float) -> AVAudioPCMBuffer {
        let total = (notes.map { $0.start }.max() ?? 0) + noteDuration
        let frameCount = AVAudioFrameCount(total * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let samples = buffer.floatChannelData![0]
        let twoPi = 2.0 * Double.pi
        for note in notes {
            let startFrame = Int(note.start * sampleRate)
            let noteFrames = Int(noteDuration * sampleRate)
            for k in 0..<noteFrames {
                let idx = startFrame + k
                guard idx < Int(frameCount) else { break }
                let t = Double(k) / sampleRate
                let env = min(1.0, t / 0.004) * exp(-t * decay)
                samples[idx] += Float(sin(twoPi * note.freq * t) * env) * volume
            }
        }
        return buffer
    }

    /// A calm looping pad arpeggio in C pentatonic.
    private func makeMusicLoop() -> AVAudioPCMBuffer {
        let pattern: [Double] = [0, 7, 4, 9, 12, 7, 4, 2]   // semitone offsets from C4
        let baseC4 = 261.63
        let step = 0.62          // seconds per note
        let total = step * Double(pattern.count) * 2
        let frameCount = AVAudioFrameCount(total * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let samples = buffer.floatChannelData![0]
        let twoPi = 2.0 * Double.pi
        let noteDur = 1.1
        for rep in 0..<2 {
            for (n, semitone) in pattern.enumerated() {
                let freq = baseC4 * pow(2.0, semitone / 12.0)
                let startFrame = Int((Double(rep) * Double(pattern.count) + Double(n)) * step * sampleRate)
                let noteFrames = Int(noteDur * sampleRate)
                for k in 0..<noteFrames {
                    let idx = startFrame + k
                    guard idx < Int(frameCount) else { break }
                    let t = Double(k) / sampleRate
                    let env = min(1.0, t / 0.05) * exp(-t * 2.2)
                    let v = sin(twoPi * freq * t) + 0.3 * sin(twoPi * freq * 2 * t)
                    samples[idx] += Float(v * env) * 0.5
                }
            }
        }
        // Normalize to avoid clipping from overlapping note tails.
        var peak: Float = 0
        for i in 0..<Int(frameCount) { peak = max(peak, abs(samples[i])) }
        if peak > 0 {
            let scale = 0.9 / peak
            for i in 0..<Int(frameCount) { samples[i] *= scale }
        }
        return buffer
    }
}
