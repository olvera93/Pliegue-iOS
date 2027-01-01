import Foundation
import Observation
import PliegueCore

struct RecordResult {
    let newBest: Bool
    let best: Int
    let medal: Medal?
}

struct PuzzleRecord {
    let stars: Int
    let bestStars: Int
    let improved: Bool
}

/// Todo lo que se guarda en el teléfono: récords, medallas, estrellas y ajustes. Sin servidor.
@Observable
final class Store {
    private let defaults = UserDefaults.standard

    private enum Key {
        static let best = "best_score"
        static let dailyDate = "daily_date"
        static let dailyBest = "daily_best"
        static let games = "games_played"
        static let medals = "medals_total"
        static let sound = "sound_on"
        static let haptics = "haptics_on"
        static let tutorial = "tutorial_done"
        static let playerName = "player_name"
        static let nameAsked = "name_asked"
        static let puzzleStars = "puzzle_stars_c1"
        static let endlessStars = "endless_stars"
    }

    private(set) var bestScore: Int
    private(set) var dailyDate: String
    private(set) var dailyBest: Int
    private(set) var gamesPlayed: Int
    private(set) var medalsTotal: Int
    private(set) var soundOn: Bool
    private(set) var hapticsOn: Bool
    private(set) var tutorialDone: Bool
    /// Nombre para las felicitaciones. Vacío si el jugador no quiso ponerlo.
    private(set) var playerName: String
    /// Verdadero cuando ya se ofreció poner el nombre, para no insistir.
    private(set) var nameAsked: Bool
    private(set) var puzzleStars: [Int]
    /// Estrellas de cada nivel de Sin fin ya resuelto.
    private(set) var endlessStars: [Int]

    init() {
        let d = UserDefaults.standard
        bestScore = d.integer(forKey: Key.best)
        dailyDate = d.string(forKey: Key.dailyDate) ?? ""
        dailyBest = d.integer(forKey: Key.dailyBest)
        gamesPlayed = d.integer(forKey: Key.games)
        medalsTotal = d.integer(forKey: Key.medals)
        soundOn = d.object(forKey: Key.sound) as? Bool ?? true
        hapticsOn = d.object(forKey: Key.haptics) as? Bool ?? true
        tutorialDone = d.bool(forKey: Key.tutorial)
        playerName = d.string(forKey: Key.playerName) ?? ""
        nameAsked = d.bool(forKey: Key.nameAsked)
        puzzleStars = d.array(forKey: Key.puzzleStars) as? [Int] ?? []
        endlessStars = d.array(forKey: Key.endlessStars) as? [Int] ?? []
    }

    func dailyBest(for dateKey: String) -> Int { dailyDate == dateKey ? dailyBest : 0 }
    func stars(for levelIndex: Int) -> Int { levelIndex < puzzleStars.count ? puzzleStars[levelIndex] : 0 }
    func isUnlocked(_ levelIndex: Int) -> Bool {
        #if DEBUG
        return true // Desde Xcode se puede probar cualquier hoja.
        #else
        return levelIndex == 0 || stars(for: levelIndex - 1) > 0
        #endif
    }
    var totalStars: Int { puzzleStars.reduce(0, +) }
    /// El nivel de Sin fin que toca jugar, contando desde 1.
    var endlessLevel: Int { endlessStars.count + 1 }

    func recordGame(score: Int, daily: Bool, dateKey: String) -> RecordResult {
        let medal = Medal.forScore(score)
        gamesPlayed += 1
        if medal != nil { medalsTotal += 1 }
        tutorialDone = true
        let previous = daily ? dailyBest(for: dateKey) : bestScore
        let best = max(previous, score)
        if daily {
            dailyDate = dateKey
            dailyBest = best
        } else {
            bestScore = best
        }
        save()
        return RecordResult(newBest: score > previous && score > 0, best: best, medal: medal)
    }

    /// Guarda las estrellas de una hoja si mejoran las anteriores.
    func recordPuzzle(levelIndex: Int, stars: Int) -> PuzzleRecord {
        record(stars, at: levelIndex, in: \.puzzleStars)
    }

    func recordEndless(level: Int, stars: Int) -> PuzzleRecord {
        record(stars, at: level - 1, in: \.endlessStars)
    }

    private func record(_ stars: Int, at index: Int, in key: ReferenceWritableKeyPath<Store, [Int]>) -> PuzzleRecord {
        var list = self[keyPath: key]
        while list.count <= index { list.append(0) }
        let previous = list[index]
        let best = max(previous, stars)
        list[index] = best
        self[keyPath: key] = list
        save()
        return PuzzleRecord(stars: stars, bestStars: best, improved: stars > previous)
    }

    func setSound(_ on: Bool) {
        soundOn = on
        save()
    }

    func setHaptics(_ on: Bool) {
        hapticsOn = on
        save()
    }

    /// Guarda el nombre sin espacios sobrantes y con un largo que cabe en pantalla.
    func setPlayerName(_ name: String) {
        playerName = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
        nameAsked = true
        save()
    }

    func skipName() {
        nameAsked = true
        save()
    }

    /// Borra récords y progreso, pero conserva el nombre y los ajustes de sonido y vibración.
    func resetProgress() {
        bestScore = 0
        dailyDate = ""
        dailyBest = 0
        gamesPlayed = 0
        medalsTotal = 0
        tutorialDone = false
        puzzleStars = []
        endlessStars = []
        save()
    }

    private func save() {
        defaults.set(bestScore, forKey: Key.best)
        defaults.set(dailyDate, forKey: Key.dailyDate)
        defaults.set(dailyBest, forKey: Key.dailyBest)
        defaults.set(gamesPlayed, forKey: Key.games)
        defaults.set(medalsTotal, forKey: Key.medals)
        defaults.set(soundOn, forKey: Key.sound)
        defaults.set(hapticsOn, forKey: Key.haptics)
        defaults.set(tutorialDone, forKey: Key.tutorial)
        defaults.set(playerName, forKey: Key.playerName)
        defaults.set(nameAsked, forKey: Key.nameAsked)
        defaults.set(puzzleStars, forKey: Key.puzzleStars)
        defaults.set(endlessStars, forKey: Key.endlessStars)
    }
}
