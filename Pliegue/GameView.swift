import PliegueCore
import SwiftUI

struct GameView: View {
    let model: GameModel
    let onExit: () -> Void
    @Environment(\.palette) private var p
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        // TimelineView redibuja en cada fotograma: las animaciones salen del reloj, no de estados.
        TimelineView(.animation) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                VStack(spacing: 0) {
                    header(now)
                    GeometryReader { geo in
                        if let state = model.state {
                            SheetView(model: model, state: state, now: now, tutorialDone: model.store.tutorialDone)
                        } else {
                            Color.clear.onAppear {
                                model.ensureStarted(aspect: Float(geo.size.height / max(geo.size.width, 1)))
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    footer
                }
                .padding(.horizontal, 20)
                overlays
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Si la app pasa a segundo plano, la partida se pausa sola.
            if phase != .active { model.pause() }
        }
    }

    // MARK: - Cabecera

    @ViewBuilder
    private func header(_ now: TimeInterval) -> some View {
        if let state = model.state, let level = model.level(for: state), let puzzle = state.puzzle {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Puzle \(level.number)").font(.display(36)).foregroundStyle(p.ink)
                    Text(loc(level.title)).font(.text(14)).foregroundStyle(p.quiet)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(verbatim: "\(puzzle.moves)").font(.display(36)).foregroundStyle(p.ink)
                    Text("dobleces · objetivo \(level.par)").font(.text(12)).foregroundStyle(p.quiet)
                }
            }
            .padding(.top, 12)
        } else {
            let state = model.state
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: formatScore(displayedScore(now))).font(.display(44)).foregroundStyle(p.ink)
                    if state?.daily == true {
                        Text("Reto diario · \(loc(Today.now().rule.name))").font(.text(13)).foregroundStyle(p.quiet)
                    }
                }
                Spacer()
                Text("racha \(formatMultiplier(Scoring.streakMultiplier(state?.streak ?? 0)))")
                    .font(.text(14, .medium))
                    .foregroundStyle(p.quiet)
                Button(action: model.pause) {
                    HStack(spacing: 5) {
                        Capsule().fill(p.ink).frame(width: 3, height: 16)
                        Capsule().fill(p.ink).frame(width: 3, height: 16)
                    }
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Pausa")
            }
            .padding(.top, 12)
            TimeLine(fraction: CGFloat(state?.timeFraction ?? 1))
                .padding(.top, 10)
        }
    }

    private func displayedScore(_ now: TimeInterval) -> Int {
        guard let s = model.state else { return 0 }
        let u = easeOut((now - model.scoreTime) / 0.5)
        return Int((Double(model.scoreFrom) + Double(s.score - model.scoreFrom) * u).rounded())
    }

    // MARK: - Pie

    @ViewBuilder
    private var footer: some View {
        if let state = model.state, let level = model.level(for: state) {
            VStack(spacing: 4) {
                Text(puzzleMessage(state, level))
                    .font(.text(16, .medium))
                    .foregroundStyle(p.ink)
                    .multilineTextAlignment(.center)
                // En una fila si cabe; en pantallas estrechas o en francés, en dos.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 0) {
                        hintButtons(state)
                        levelButtons
                    }
                    VStack(spacing: 0) {
                        HStack(spacing: 8) { hintButtons(state) }
                        HStack(spacing: 8) { levelButtons }
                    }
                }
            }
            .padding(.bottom, 4)
        } else {
            Text(hint)
                .font(.text(17, .medium))
                .foregroundStyle(p.ink)
                .multilineTextAlignment(.center)
                .frame(height: 56)
                .animation(.easeInOut(duration: 0.3), value: hint)
        }
    }

    @ViewBuilder
    private func hintButtons(_ state: GameState) -> some View {
        if HintAds.isAvailable {
            QuietButton(title: "Pista (ver video)", enabled: state.phase == .playing && model.hint == nil && model.hintStatus != .loading, action: model.requestHint)
        }
        QuietButton(title: "Deshacer", enabled: model.undoCount > 0 && state.phase == .playing, action: model.undo)
    }

    @ViewBuilder
    private var levelButtons: some View {
        QuietButton(title: "Reiniciar", action: model.restart)
        QuietButton(title: "Niveles", action: onExit)
    }

    private func puzzleMessage(_ state: GameState, _ level: PuzzleLevel) -> String {
        if model.hint != nil {
            return state.hasMovingHoles
                ? String(localized: "Dobla por la línea y suelta cuando los huecos lleguen a los círculos")
                : String(localized: "Dobla por la línea punteada")
        }
        switch model.hintStatus {
        case .loading: return String(localized: "Buscando una pista…")
        case .deadEnd: return String(localized: "Desde aquí no hay salida: deshaz un doblez")
        case .unavailable: return String(localized: "Ahora no hay video disponible. Prueba más tarde.")
        case .none: break
        }
        if state.lastOutcome?.stained == true { return String(localized: "Una mancha bloquea ese doblez") }
        return loc(level.hint)
    }

    private var hint: String {
        guard let s = model.state else { return "" }
        let tutorialDone = model.store.tutorialDone
        if s.phase == .ready && s.daily { return String(localized: "Regla de hoy: \(loc(Today.now().rule.description).lowercased())") }
        if s.phase == .ready { return String(localized: "Agarra un borde y dobla la hoja") }
        if !tutorialDone && s.stageIndex == 1 && s.elapsedMs < 16_000 { return String(localized: "Un doblez puede llevar varios puntos") }
        if !tutorialDone && s.stageIndex == 2 && s.elapsedMs < 26_000 { return String(localized: "Evita las manchas") }
        return ""
    }

    // MARK: - Capas

    @ViewBuilder
    private var overlays: some View {
        if let state = model.state {
            if state.phase == .paused {
                Overlay(opacity: 0.94) {
                    VStack(spacing: 12) {
                        Text("Pausa").font(.display(48)).foregroundStyle(p.ink).padding(.bottom, 16)
                        PillButton(title: "Continuar", action: model.resume)
                        PillButton(title: "Reiniciar", primary: false, action: model.restart)
                        QuietButton(title: "Salir", action: onExit)
                    }
                }
            } else if state.phase == .finished {
                Group {
                    if let puzzle = state.puzzle, let level = model.level(for: state) {
                        PuzzleResultView(
                            store: model.store, level: level, progress: puzzle,
                            endsChapter: Puzzle.endsChapter(puzzle.levelIndex),
                            hasNext: puzzle.levelIndex < Puzzle.levels.count - 1,
                            onNext: { if !model.nextPuzzleLevel() { onExit() } },
                            onRetry: model.restart,
                            onLevels: onExit
                        )
                    } else {
                        ResultView(store: model.store, state: state, result: model.result, onAgain: model.restart, onHome: onExit)
                    }
                }
                .transition(.opacity)
            }
        }
    }
}

// MARK: - Hoja con gestos

private struct SheetView: View {
    let model: GameModel
    let state: GameState
    let now: TimeInterval
    let tutorialDone: Bool
    @Environment(\.palette) private var p
    @State private var dragging = false
    @State private var grabbed = false

    var body: some View {
        GeometryReader { geo in
            let rect = SheetRect.fit(geo.size, aspect: state.aspect)
            let visuals = makeVisuals()
            let preview = model.preview(state)
            let config = model.config
            Canvas { ctx, _ in
                SheetRenderer.draw(ctx, state: state, preview: preview, visuals: visuals, palette: p, rect: rect, config: config)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if !dragging {
                            dragging = true
                            grabbed = model.dragStart(rect.units(value.startLocation))
                        }
                        if grabbed { model.dragMove(rect.units(value.location)) }
                    }
                    .onEnded { _ in
                        if grabbed { model.dragEnd() }
                        dragging = false
                        grabbed = false
                    }
            )
        }
    }

    private func makeVisuals() -> SheetVisuals {
        let hasOutcome = state.lastOutcome != nil
        let sinceFold = now - model.foldTime
        // La solapa se queda doblada 0,11 s y se despliega en 0,22 s.
        let foldK: Double = hasOutcome ? (sinceFold < 0.11 ? 1 : 1 - easeInOut((sinceFold - 0.11) / 0.22)) : 0
        let burst: Double = hasOutcome ? clamp01(sinceFold / 0.8) : 1
        let delay = state.foldCount > 0 ? 0.26 : 0
        let appear = easeOut((now - model.layoutTime - delay) / 0.32)

        // Dedo fantasma: antes del primer doblez de la primera partida, y en la primera hoja de puzle.
        let firstPuzzle = state.puzzle.map { $0.levelIndex == 0 && $0.moves == 0 } ?? false
        let showGhost = (state.phase == .ready && !tutorialDone) || (firstPuzzle && state.phase == .playing)
        var ghost: Vec2?
        var ghostAlpha: Float = 0
        if showGhost {
            let t = now.truncatingRemainder(dividingBy: 2.4) / 2.4
            let y = firstPuzzle ? (state.dots.first?.pos.y ?? state.aspect * 0.5) : state.aspect * 0.55
            let endX: Float = firstPuzzle ? 0.9 : 0.62
            let u = Float(clamp01((t - 0.15) / 0.6))
            let eased = u * u * (3 - 2 * u)
            ghost = lerp(Vec2(0.02, y), Vec2(endX, y), eased)
            ghostAlpha = Float(clamp01(t / 0.12) * (1 - clamp01((t - 0.8) / 0.15)))
        }
        return SheetVisuals(foldK: Float(foldK), burst: Float(burst), appear: Float(appear), ghost: ghost, ghostAlpha: ghostAlpha, hint: model.hint)
    }
}

// MARK: - Piezas

private struct TimeLine: View {
    let fraction: CGFloat
    @Environment(\.palette) private var p

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(p.ink.opacity(0.15))
                Capsule().fill(p.ink.opacity(0.85)).frame(width: geo.size.width * max(0, min(1, fraction)))
            }
        }
        .frame(height: 4)
    }
}

/// Capa que tapa el juego y absorbe los toques.
private struct Overlay<Content: View>: View {
    let opacity: Double
    @ViewBuilder let content: Content
    @Environment(\.palette) private var p

    var body: some View {
        ZStack {
            p.paper.opacity(opacity).ignoresSafeArea().contentShape(Rectangle()).onTapGesture {}
            content.padding(24)
        }
    }
}

private struct ResultView: View {
    let store: Store
    let state: GameState
    let result: RecordResult?
    let onAgain: () -> Void
    let onHome: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        // Translúcida: detrás queda la hoja con todas las marcas de pliegue de la partida.
        Overlay(opacity: 0.86) {
            VStack(spacing: 0) {
                if result?.newBest == true || Medal.forScore(state.score) != nil {
                    Praise(store: store, perfect: false).padding(.bottom, 12)
                }
                if result?.newBest == true {
                    (state.daily ? Text("MEJOR DEL DÍA") : Text("NUEVO RÉCORD"))
                        .font(.text(14, .semibold)).tracking(3).foregroundStyle(p.accent)
                } else {
                    Spacer().frame(height: 18)
                }
                Text(verbatim: formatScore(state.score)).font(.display(88)).foregroundStyle(p.ink)
                Text("puntos · \(state.foldCount) pliegues").font(.text(16)).foregroundStyle(p.quiet)
                HStack(spacing: 28) {
                    stat("Mejor doblez", "+" + formatScore(state.bestFoldPoints))
                    stat("Encajados", "\(state.matchedTotal)")
                    stat("Perfectos", "\(state.perfectTotal)")
                }
                .padding(.top, 28)
                VStack(spacing: 2) {
                    if let medal = Medal.forScore(state.score) {
                        Text(medalText(medal)).font(.text(18, .medium)).foregroundStyle(p.accent)
                    }
                    if let next = Medal.allCases.first(where: { state.score < $0.threshold }) {
                        Text(missingText(next.threshold - state.score, for: next))
                            .font(.text(15)).foregroundStyle(p.quiet)
                    }
                    if let result {
                        (state.daily ? Text("Mejor de hoy: \(formatScore(result.best))") : Text("Récord: \(formatScore(result.best))"))
                            .font(.text(15)).foregroundStyle(p.quiet).padding(.top, 6)
                    }
                }
                .padding(.top, 24)
                PillButton(title: "Otra vez", action: onAgain).padding(.top, 36)
                QuietButton(title: "Inicio", action: onHome).padding(.top, 8)
            }
        }
    }

    private func stat(_ label: LocalizedStringKey, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(verbatim: value).font(.text(22, .medium)).foregroundStyle(p.ink)
            Text(label).font(.text(13)).foregroundStyle(p.quiet)
        }
    }
}

private struct PuzzleResultView: View {
    let store: Store
    let level: PuzzleLevel
    let progress: PuzzleProgress
    let endsChapter: Bool
    let hasNext: Bool
    let onNext: () -> Void
    let onRetry: () -> Void
    let onLevels: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        Overlay(opacity: 0.88) {
            VStack(spacing: 0) {
                Praise(store: store, perfect: progress.stars == 3).padding(.bottom, 12)
                Text("Puzle \(level.number) resuelto").font(.text(15, .medium)).foregroundStyle(p.quiet)
                Text(loc(level.title)).font(.display(44)).foregroundStyle(p.ink).multilineTextAlignment(.center)
                StarRow(filled: progress.stars, size: 44, spacing: 14).padding(.top, 24)
                (progress.moves == 1
                    ? Text("\(progress.moves) doblez · objetivo \(level.par)")
                    : Text("\(progress.moves) dobleces · objetivo \(level.par)"))
                    .font(.text(16)).foregroundStyle(p.quiet).padding(.top, 16)
                if progress.stars < 3 {
                    (level.par == 1 ? Text("Se puede en \(level.par) doblez") : Text("Se puede en \(level.par) dobleces"))
                        .font(.text(15, .medium)).foregroundStyle(p.accent)
                }
                VStack(spacing: 16) {
                    if endsChapter {
                        Text("Capítulo completo").font(.text(18, .medium)).foregroundStyle(p.accent)
                    }
                    if hasNext {
                        PillButton(title: "Siguiente", action: onNext)
                    }
                }
                .padding(.top, 36)
                PillButton(title: "Repetir", primary: false, action: onRetry).padding(.top, 10)
                QuietButton(title: "Niveles", action: onLevels).padding(.top, 4)
            }
        }
    }
}
