import Foundation

/// Reglas del juego en Swift puro. Cada función recibe un estado y devuelve uno nuevo. El único
/// estado interno es el generador de números al azar, que se reinicia con la semilla en `start`
/// para que una partida sea reproducible.
public final class GameEngine {
    public let config: GameConfig
    private var random = SeededRandom(seed: 0)
    private let generator: SheetGenerator

    public init(config: GameConfig = GameConfig()) {
        self.config = config
        self.generator = SheetGenerator(config: config)
    }

    public func start(seed: Int64, aspect: Float, daily: Bool = false) -> GameState {
        random = SeededRandom(seed: seed)
        let base = GameState(phase: .ready, aspect: aspect, seed: seed, daily: daily, durationMs: config.durationMs)
        return withNewLayout(base)
    }

    /// Una hoja del modo Puzle: sin reloj, con las posiciones fijas del nivel.
    public func startPuzzle(_ level: PuzzleLevel, index: Int) -> GameState {
        var id = 1
        var dots: [InkDot] = []
        for (i, p) in level.dots.enumerated() {
            dots.append(InkDot(id: id, pos: p, color: level.colors.isEmpty ? nil : level.colors[i]))
            id += 1
        }
        var holes: [Hole] = []
        for (i, p) in level.holes.enumerated() {
            let sway = level.motions.first { $0.hole == i }.map { Sway(home: p, by: $0.by) }
            holes.append(Hole(id: id, pos: p, radius: level.holeRadius, sway: sway, color: level.colors.isEmpty ? nil : level.colors[i]))
            id += 1
        }
        var stains: [Stain] = []
        for p in level.stains { stains.append(Stain(id: id, pos: p, radius: config.stainRadius)); id += 1 }
        var state = GameState(phase: .playing, aspect: Puzzle.aspect, seed: 0, daily: false, durationMs: config.durationMs)
        state.dots = dots
        state.holes = holes
        state.stains = stains
        state.layoutId = 1
        state.nextId = id
        state.puzzle = PuzzleProgress(levelIndex: index, par: level.par)
        return state
    }

    /// Avanza el tiempo. Solo corre en `.playing`: en `.ready` el reloj espera al primer doblez.
    public func tick(_ state: GameState, dtMs: Int64) -> GameState {
        if state.phase != .playing || dtMs <= 0 { return state }
        // El Puzle no tiene límite de tiempo: el reloj solo mueve los huecos.
        if state.puzzle != nil { return withClock(state, elapsedMs: state.elapsedMs + dtMs) }
        var next = state
        let elapsed = state.elapsedMs + dtMs
        if elapsed >= state.durationMs {
            next.elapsedMs = state.durationMs
            next.phase = .finished
            next.drag = nil
            return next
        }
        next.elapsedMs = elapsed
        next.stageIndex = config.stageIndex(at: elapsed)
        next.idleMs = state.idleMs + dtMs
        next.holes = drift(state.holes, aspect: state.aspect, dtMs: dtMs)
        if next.idleMs >= config.idleRenewMs && next.drag == nil { next = withNewLayout(next) }
        return next
    }

    /// Coloca los huecos con vaivén donde les toca en ese momento.
    public func withClock(_ state: GameState, elapsedMs: Int64) -> GameState {
        guard state.hasMovingHoles else { return state }
        var next = state
        next.elapsedMs = elapsedMs
        let turn = Double(elapsedMs % config.swayPeriodMs) / Double(config.swayPeriodMs)
        let k = Float(sin(2 * Double.pi * turn))
        next.holes = state.holes.map { hole in
            guard let sway = hole.sway else { return hole }
            var moved = hole
            moved.pos = sway.home + sway.by * k
            return moved
        }
        return next
    }

    /// Empieza un gesto si el toque está cerca del borde de la hoja; si no, devuelve nil.
    public func beginDrag(_ state: GameState, at p: Vec2) -> GameState? {
        guard state.phase == .ready || state.phase == .playing else { return nil }
        let onSheet = FoldMath.clampToSheet(p, state.aspect)
        if p.distance(to: onSheet) > config.edgeGrab { return nil }
        if FoldMath.distanceToEdge(onSheet, state.aspect) > config.edgeGrab { return nil }
        var next = state
        next.drag = Fold(grab: onSheet, to: onSheet)
        return next
    }

    public func updateDrag(_ state: GameState, to p: Vec2) -> GameState {
        guard let drag = state.drag else { return state }
        var next = state
        next.drag = Fold(grab: drag.grab, to: p)
        return next
    }

    public func cancelDrag(_ state: GameState) -> GameState {
        var next = state
        next.drag = nil
        return next
    }

    /// Termina el gesto: si el dedo se alejó lo suficiente del agarre, se confirma el doblez.
    public func endDrag(_ state: GameState) -> GameState {
        guard let fold = state.drag else { return state }
        let cleared = cancelDrag(state)
        if FoldMath.length(fold) < config.minDrag { return cleared }
        return commit(cleared, fold: fold)
    }

    /// Lo que pasaría si se soltara ahora: para iluminar huecos durante el arrastre.
    public func preview(_ state: GameState) -> FoldResolution? {
        guard let fold = state.drag, FoldMath.length(fold) >= config.minDrag else { return nil }
        return FoldResolver.resolve(dots: state.dots, holes: state.holes, stains: state.stains, fold: fold, perfectRatio: config.perfectRatio)
    }

    public func commit(_ state: GameState, fold: Fold) -> GameState {
        guard state.phase == .ready || state.phase == .playing else { return state }
        if let puzzle = state.puzzle { return commitPuzzle(state, fold: fold, puzzle: puzzle) }

        let res = FoldResolver.resolve(dots: state.dots, holes: state.holes, stains: state.stains, fold: fold, perfectRatio: config.perfectRatio)
        let matched = res.matches.count
        let perfects = res.matches.filter(\.perfect).count
        let points = Scoring.foldPoints(matched: matched, perfects: perfects, streak: state.streak)
        let usedDots = Set(res.matches.map(\.dot.id))
        let usedHoles = Set(res.matches.map(\.hole.id))

        var next = state
        next.phase = .playing
        next.score = state.score + points
        next.streak = (matched == 0 || res.stained) ? 0 : state.streak + 1
        next.dots = state.dots.filter { !usedDots.contains($0.id) }
        next.holes = state.holes.filter { !usedHoles.contains($0.id) }
        next.creases = appendCrease(state.creases, fold: fold, aspect: state.aspect)
        next.lastOutcome = FoldOutcome(fold: fold, matches: res.matches, stained: res.stained, points: points,
                                       multiplier: Scoring.streakMultiplier(state.streak))
        next.foldCount = state.foldCount + 1
        next.idleMs = matched > 0 ? 0 : state.idleMs
        next.bestFoldPoints = max(state.bestFoldPoints, points)
        next.matchedTotal = state.matchedTotal + matched
        next.perfectTotal = state.perfectTotal + perfects
        if next.dots.isEmpty { next = withNewLayout(next) }
        return next
    }

    public func pause(_ state: GameState) -> GameState {
        var next = state
        next.drag = nil
        // Sin reloj no hay nada que pausar.
        if state.puzzle == nil && (state.phase == .ready || state.phase == .playing) {
            next.phase = .paused
            next.pausedFrom = state.phase
        }
        return next
    }

    public func resume(_ state: GameState) -> GameState {
        guard state.phase == .paused else { return state }
        var next = state
        next.phase = state.pausedFrom ?? .ready
        next.pausedFrom = nil
        return next
    }

    /// Reglas del Puzle: un doblez que lleva un punto a una mancha se rechaza entero y no cuenta.
    /// Un doblez que no encaja nada tampoco cuenta. La hoja se resuelve al quedarse sin puntos.
    private func commitPuzzle(_ state: GameState, fold: Fold, puzzle: PuzzleProgress) -> GameState {
        let res = FoldResolver.resolve(dots: state.dots, holes: state.holes, stains: state.stains, fold: fold, perfectRatio: config.perfectRatio)
        var next = state
        next.foldCount = state.foldCount + 1
        if res.stained {
            next.lastOutcome = FoldOutcome(fold: fold, matches: [], stained: true, points: 0, multiplier: 1)
            return next
        }
        let matched = res.matches.count
        let usedDots = Set(res.matches.map(\.dot.id))
        let usedHoles = Set(res.matches.map(\.hole.id))
        next.dots = state.dots.filter { !usedDots.contains($0.id) }
        next.holes = state.holes.filter { !usedHoles.contains($0.id) }
        next.creases = appendCrease(state.creases, fold: fold, aspect: state.aspect)
        next.panes = state.panes + panes(for: res.matches, in: state)
        next.lastOutcome = FoldOutcome(fold: fold, matches: res.matches, stained: false, points: 0, multiplier: 1)
        next.matchedTotal = state.matchedTotal + matched
        next.perfectTotal = state.perfectTotal + res.matches.filter(\.perfect).count
        var progress = puzzle
        progress.moves = puzzle.moves + (matched > 0 ? 1 : 0)
        let solved = next.dots.isEmpty
        progress.stars = solved ? Puzzle.stars(moves: progress.moves, par: puzzle.par) : 0
        next.puzzle = progress
        next.phase = solved ? .finished : .playing
        return next
    }

    /// Los trozos de vidrio que pintan esos encajes. La frontera entre dos huecos es justo el pliegue
    /// que llevaría uno al otro, así que basta recortar la hoja por cada uno de esos pliegues.
    private func panes(for matches: [Match], in state: GameState) -> [Pane] {
        let centers = state.holes.map(\.home) + state.panes.map(\.center)
        return matches.compactMap { match in
            guard let color = match.hole.color else { return nil }
            let center = match.hole.home
            let shape = centers.filter { $0 != center }.reduce(FoldMath.sheet(state.aspect)) { shape, other in
                FoldMath.clipPolygon(shape, Fold(grab: other, to: center), keepFlap: false)
            }
            return Pane(color: color, center: center, shape: shape)
        }
    }

    private func appendCrease(_ creases: [Crease], fold: Fold, aspect: Float) -> [Crease] {
        var all = creases
        if let c = FoldMath.creaseSegment(fold, aspect) { all.append(c) }
        return Array(all.suffix(config.maxCreases))
    }

    private func withNewLayout(_ state: GameState) -> GameState {
        let stage = config.stages[state.stageIndex]
        let layout = generator.generate(stage: stage, aspect: state.aspect, random: &random, firstId: state.nextId)
        var next = state
        next.dots = layout.dots
        next.holes = layout.holes
        next.stains = layout.stains
        next.nextId = layout.nextId
        next.layoutId = state.layoutId + 1
        next.idleMs = 0
        return next
    }

    /// Mueve los huecos que derivan y los hace rebotar dentro del margen.
    private func drift(_ holes: [Hole], aspect: Float, dtMs: Int64) -> [Hole] {
        guard holes.contains(where: { $0.drift != .zero }) else { return holes }
        let dt = Float(dtMs) / 1000
        let m = config.margin
        return holes.map { (h: Hole) -> Hole in
            guard h.drift != .zero else { return h }
            var vx = h.drift.x
            var vy = h.drift.y
            var x = h.pos.x + vx * dt
            var y = h.pos.y + vy * dt
            if x < m || x > 1 - m {
                vx = -vx
                x = min(max(x, m), 1 - m)
            }
            if y < m || y > aspect - m {
                vy = -vy
                y = min(max(y, m), aspect - m)
            }
            var moved = h
            moved.pos = Vec2(x, y)
            moved.drift = Vec2(vx, vy)
            return moved
        }
    }
}
