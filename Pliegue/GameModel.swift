import Foundation
import Observation
import PliegueCore
import QuartzCore

/// La fecha de hoy para el Reto diario: semilla, clave de guardado y regla del día.
struct Today {
    let key: String
    let seed: Int64
    let rule: DailyRule

    static func now() -> Today {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        let y = c.year ?? 2026, m = c.month ?? 1, d = c.day ?? 1
        let epochDay = daysFromCivil(y, m, d)
        return Today(
            key: String(format: "%04ld%02ld%02ld", y, m, d),
            seed: Daily.seed(year: y, month: m, day: d),
            rule: Daily.rule(forEpochDay: epochDay)
        )
    }

    /// Días desde el 1 de enero de 1970 para una fecha del calendario (algoritmo de H. Hinnant).
    /// Da el mismo número que LocalDate.toEpochDay() en Android, así la regla coincide en ambos.
    static func daysFromCivil(_ year: Int, _ month: Int, _ day: Int) -> Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (month + 9) % 12
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }
}

/// Lo que se está jugando, para poder repetirlo o pasar al siguiente.
private enum Session: Equatable {
    case timed(daily: Bool)
    /// Posición en `Puzzle.levels`.
    case puzzle(Int)
    /// Número del nivel, desde 1.
    case endless(Int)
}

enum HintStatus {
    case none
    /// Buscando el doblez o cargando el video.
    case loading
    /// Desde aquí no hay solución: hay que deshacer.
    case deadEnd
    /// No se pudo mostrar el video.
    case unavailable
}

/// Recibe los fotogramas de CADisplayLink sin que el enlace retenga al modelo.
private final class DisplayLinkProxy: NSObject {
    var onFrame: ((CFTimeInterval) -> Void)?
    @objc func tick(_ link: CADisplayLink) { onFrame?(link.timestamp) }
}

/// Une el motor con la interfaz: guarda el estado, traduce gestos y fotogramas en llamadas al motor
/// y avisa de los eventos de sonido y vibración. También guarda récords y estrellas.
@Observable
final class GameModel {
    let store = Store()

    private(set) var state: GameState?
    private(set) var result: RecordResult?
    private(set) var puzzleRecord: PuzzleRecord?
    private(set) var undoCount = 0

    /// Lo que enseña la pista. Sigue a la vista hasta que encaja algún punto o cambia la hoja.
    private(set) var hint: Hint?
    /// Desde cuándo la hoja puede enseñar el doblez de la pista ella sola.
    private(set) var hintStart: TimeInterval = 0
    private(set) var hintStatus = HintStatus.none
    /// Enseña el video voluntario y dice si se ganó la pista.
    @ObservationIgnored var watchVideo: (_ stillWanted: @MainActor () -> Bool) async -> VideoOutcome = { _ in .unavailable }

    // Momentos de cada cambio, para que la vista calcule las animaciones a partir del reloj.
    private(set) var foldTime: TimeInterval = 0
    private(set) var layoutTime: TimeInterval = 0
    private(set) var scoreFrom = 0
    private(set) var scoreTime: TimeInterval = 0

    @ObservationIgnored var onEvent: ((GameEvent) -> Void)?

    private let baseEngine = GameEngine()
    @ObservationIgnored private var engine = GameEngine()
    @ObservationIgnored private var history: [GameState] = []
    private var session = Session.timed(daily: false)
    /// La hoja de Sin fin que se está jugando.
    private var endlessSheet: PuzzleLevel?
    /// Hojas de Sin fin que se están creando o ya están listas, por número.
    @ObservationIgnored private var sheets: [Int: Task<PuzzleLevel, Never>] = [:]
    @ObservationIgnored private var previewMatches = 0
    @ObservationIgnored private var link: CADisplayLink?
    private let proxy = DisplayLinkProxy()
    @ObservationIgnored private var lastTimestamp: CFTimeInterval = 0
    @ObservationIgnored private var carryMs: Double = 0

    init() {
        proxy.onFrame = { [weak self] t in self?.onFrame(t) }
    }

    var config: GameConfig { engine.config }

    func level(for state: GameState) -> PuzzleLevel? {
        guard let p = state.puzzle else { return nil }
        return isEndless ? endlessSheet : Puzzle.levels[p.levelIndex]
    }

    var isEndless: Bool {
        if case .endless = session { return true }
        return false
    }

    /// Número del nivel de Sin fin que aún se está creando, si hay uno.
    var preparingLevel: Int? {
        if state == nil, case .endless(let number) = session { return number }
        return nil
    }

    // MARK: - Sesiones

    func newGame(daily: Bool) { begin(.timed(daily: daily)) }

    func newPuzzle(_ index: Int) { begin(.puzzle(min(max(index, 0), Puzzle.levels.count - 1))) }

    /// Sigue en el nivel de Sin fin que toca.
    func newEndless() { begin(.endless(store.endlessLevel)) }

    func restart() { clearSession() }

    /// Pasa a la siguiente hoja; devuelve false si era la última de los capítulos.
    func nextPuzzleLevel() -> Bool {
        switch session {
        case .timed: return false
        case .puzzle(let index):
            guard index < Puzzle.levels.count - 1 else { return false }
            newPuzzle(index + 1)
        case .endless(let number): begin(.endless(number + 1))
        }
        return true
    }

    /// Al salir se olvida la sesión: una hoja que aún se esté creando ya no debe empezar sola.
    func leave() { begin(.timed(daily: false)) }

    private func begin(_ next: Session) {
        session = next
        clearSession()
    }

    private func clearSession() {
        stopLoop()
        state = nil
        result = nil
        puzzleRecord = nil
        history.removeAll()
        undoCount = 0
        clearHint()
    }

    /// Arranca la partida con la proporción de la hoja medida en pantalla (alto / ancho).
    func ensureStarted(aspect: Float) {
        guard state == nil else { return }
        let first: GameState
        switch session {
        case .puzzle(let index):
            engine = baseEngine
            first = engine.startPuzzle(Puzzle.levels[index], index: index)
        case .endless(let number):
            guard let sheet = endlessSheet, sheet.number == number else {
                prepareEndless(number)
                return
            }
            engine = baseEngine
            first = engine.startPuzzle(sheet, index: number - 1)
        case .timed(daily: true):
            // Misma semilla, misma proporción y misma regla para todos ese día.
            let today = Today.now()
            engine = GameEngine(config: today.rule.apply(GameConfig()))
            first = engine.start(seed: today.seed, aspect: Daily.aspect, daily: true)
        case .timed(daily: false):
            engine = baseEngine
            first = engine.start(seed: Int64.random(in: 1...Int64.max), aspect: min(max(aspect, 1.0), 2.2))
        }
        scoreFrom = 0
        apply(first)
    }

    /// Crea la hoja fuera del hilo principal y la empieza si el jugador sigue esperando ese nivel.
    /// Después adelanta la siguiente, para que pasar de nivel sea inmediato.
    private func prepareEndless(_ number: Int) {
        sheets = sheets.filter { $0.key >= number }
        Task { @MainActor [weak self] in
            guard let sheet = await self?.sheet(number).value, let self, self.preparingLevel == number else { return }
            self.endlessSheet = sheet
            self.ensureStarted(aspect: Puzzle.aspect)
            _ = self.sheet(number + 1)
        }
    }

    private func sheet(_ number: Int) -> Task<PuzzleLevel, Never> {
        if let known = sheets[number] { return known }
        let task = Task.detached(priority: .userInitiated) { Endless.level(number) }
        sheets[number] = task
        return task
    }

    // MARK: - Gestos

    /// Devuelve true si el toque agarró la hoja.
    func dragStart(_ p: Vec2) -> Bool {
        guard let s = state, let next = engine.beginDrag(s, at: hint?.guidedGrab(p) ?? p) else { return false }
        previewMatches = 0
        apply(next)
        return true
    }

    func dragMove(_ p: Vec2) {
        guard let s = state else { return }
        var next = engine.updateDrag(s, to: p)
        if let hint, let drag = next.drag { next.drag = hint.guided(drag) }
        apply(next)
        let hits = engine.preview(next)?.matches.count ?? 0
        if hits > previewMatches { onEvent?(.previewHit) }
        previewMatches = hits
    }

    func dragEnd() {
        guard let s = state else { return }
        hintStart = Date().timeIntervalSinceReferenceDate + 0.8
        let next = engine.endDrag(s)
        if next.foldCount > s.foldCount, s.puzzle != nil, next.lastOutcome?.matches.isEmpty == false {
            history.append(engine.cancelDrag(s))
            undoCount = history.count
        }
        apply(next)
        guard next.foldCount > s.foldCount, let outcome = next.lastOutcome else { return }
        onEvent?(.folded)
        if !outcome.matches.isEmpty { onEvent?(.matched(count: outcome.matches.count, perfects: outcome.perfects)) }
        if outcome.stained { onEvent?(.stained) }
    }

    func dragCancel() {
        guard let s = state else { return }
        apply(engine.cancelDrag(s))
    }

    func preview(_ s: GameState) -> FoldResolution? { engine.preview(s) }

    /// Vuelve la hoja de puzle al estado de antes del último doblez que encajó algo.
    func undo() {
        guard let current = state, current.puzzle != nil, current.phase != .finished,
              let previous = history.popLast() else { return }
        undoCount = history.count
        var restored = previous
        restored.drag = nil
        restored.lastOutcome = nil
        // Los contadores siguen subiendo para que la vista no repita animaciones viejas.
        restored.foldCount = current.foldCount
        restored.layoutId = current.layoutId + 1
        // El vaivén de los huecos no retrocede al deshacer.
        apply(engine.withClock(restored, elapsedMs: current.elapsedMs))
    }

    func pause() {
        guard let s = state else { return }
        apply(engine.pause(s))
    }

    func resume() {
        guard let s = state else { return }
        apply(engine.resume(s))
    }

    // MARK: - Pista

    /// Primero busca el doblez, fuera del hilo principal porque las hojas grandes tardan un momento.
    /// Si no hay salida, lo dice sin video: nadie ve un anuncio para que le pidan deshacer.
    func requestHint() {
        guard let s = state, s.puzzle != nil, s.phase == .playing, hintStatus != .loading, hint == nil else { return }
        hintStatus = .loading
        Task { @MainActor [weak self] in
            let found = await Task.detached(priority: .userInitiated) { PuzzleSolver.hint(s) }.value
            guard let self, self.isWaitingHint(from: s) else { return }
            guard let found else {
                self.hintStatus = .deadEnd
                return
            }
            let outcome = await self.watchVideo { self.isWaitingHint(from: s) }
            guard self.isWaitingHint(from: s) else { return }
            switch outcome {
            case .earned:
                self.hintStatus = .none
                self.hint = found
                self.hintStart = Date().timeIntervalSinceReferenceDate + 0.4
            case .skipped: self.hintStatus = .none
            case .unavailable: self.hintStatus = .unavailable
            }
        }
    }

    /// La pista solo vale si la hoja sigue igual que cuando se pidió.
    private func isWaitingHint(from s: GameState) -> Bool {
        guard hintStatus == .loading, let now = state else { return false }
        return now.foldCount == s.foldCount && now.layoutId == s.layoutId && now.puzzle?.levelIndex == s.puzzle?.levelIndex
    }

    private func clearHint() {
        hint = nil
        hintStatus = .none
    }

    // MARK: - Estado y bucle

    private func apply(_ next: GameState) {
        let old = state
        let now = Date().timeIntervalSinceReferenceDate
        if old?.layoutId != next.layoutId { layoutTime = now }
        if old?.layoutId != next.layoutId || old?.dots.count != next.dots.count {
            clearHint()
        } else if old?.foldCount != next.foldCount {
            // Un doblez que no encaja nada no gasta la pista: el jugador ya vio el video.
            hintStatus = .none
        }
        if let old, old.score != next.score {
            scoreFrom = old.score
            scoreTime = now
        }
        if let old, old.foldCount != next.foldCount { foldTime = now }
        state = next

        if next.phase == .playing && (next.puzzle == nil || next.hasMovingHoles) { startLoop() } else { stopLoop() }
        if let old, old.phase != .finished, next.phase == .finished { onFinished(next) }
    }

    private func onFinished(_ final: GameState) {
        onEvent?(.finished)
        if let p = final.puzzle {
            puzzleRecord = isEndless
                ? store.recordEndless(level: p.levelIndex + 1, stars: p.stars)
                : store.recordPuzzle(levelIndex: p.levelIndex, stars: p.stars)
        } else {
            result = store.recordGame(score: final.score, daily: final.daily, dateKey: Today.now().key)
        }
    }

    private func startLoop() {
        guard link == nil else { return }
        lastTimestamp = 0
        carryMs = 0
        let l = CADisplayLink(target: proxy, selector: #selector(DisplayLinkProxy.tick(_:)))
        l.add(to: .main, forMode: .common)
        link = l
    }

    private func stopLoop() {
        link?.invalidate()
        link = nil
    }

    /// Avanza el motor con los milisegundos transcurridos, sin perder fracciones.
    private func onFrame(_ timestamp: CFTimeInterval) {
        guard let s = state else { return }
        if lastTimestamp == 0 {
            lastTimestamp = timestamp
            return
        }
        carryMs += (timestamp - lastTimestamp) * 1000
        lastTimestamp = timestamp
        let ms = Int64(carryMs)
        carryMs -= Double(ms)
        // Tras un tirón largo, como mucho 50 ms de golpe.
        if ms > 0 { apply(engine.tick(s, dtMs: min(ms, 50))) }
    }
}
