import AVFoundation
import PliegueCore
import UIKit

/// Sonidos cortos de papel y tinta. Cada sonido tiene varias copias para poder sonar encimado.
final class SoundPlayer {
    private var players: [String: [AVAudioPlayer]] = [:]
    private var nextIndex: [String: Int] = [:]

    init() {
        // .ambient respeta el interruptor de silencio y no corta la música del usuario.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for name in ["fold", "stain", "finish", "note_c", "note_e", "note_g", "note_c2"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "m4a") else { continue }
            players[name] = (0..<3).compactMap { _ -> AVAudioPlayer? in
                let p = try? AVAudioPlayer(contentsOf: url)
                p?.prepareToPlay()
                return p
            }
            nextIndex[name] = 0
        }
    }

    func play(_ name: String, volume: Float = 0.7) {
        guard let list = players[name], !list.isEmpty else { return }
        let i = nextIndex[name, default: 0]
        nextIndex[name] = (i + 1) % list.count
        let p = list[i]
        p.volume = volume
        p.currentTime = 0
        p.play()
    }
}

/// Une los eventos del juego con el sonido y la vibración, según los ajustes guardados.
final class Feedback {
    private let sound = SoundPlayer()
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let notify = UINotificationFeedbackGenerator()

    func handle(_ event: GameEvent, soundOn: Bool, hapticsOn: Bool) {
        if soundOn { playSound(event) }
        if hapticsOn { vibrate(event) }
    }

    private func playSound(_ event: GameEvent) {
        switch event {
        case .folded:
            sound.play("fold")
        case let .matched(count, perfects):
            // Una nota por punto: do, mi, sol. Un Perfecto añade el do agudo.
            let player = sound
            let notes = Array(["note_c", "note_e", "note_g"].prefix(count))
            for (i, note) in notes.enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.07 * Double(i)) { player.play(note, volume: 0.6) }
            }
            if perfects > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.07 * Double(notes.count) + 0.09) {
                    player.play("note_c2", volume: 0.4)
                }
            }
        case .stained:
            sound.play("stain", volume: 0.8)
        case .finished:
            sound.play("finish", volume: 0.6)
        case .previewHit:
            break
        }
    }

    private func vibrate(_ event: GameEvent) {
        switch event {
        case .previewHit: light.impactOccurred()
        case .matched: notify.notificationOccurred(.success)
        case .stained: notify.notificationOccurred(.error)
        case .folded, .finished: break
        }
    }
}
