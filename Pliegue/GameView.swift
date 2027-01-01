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
                overlays(now)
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
                    (model.isEndless ? Text("Nivel \(level.number)") : Text("Puzle \(level.number)"))
                        .font(.display(36)).foregroundStyle(p.ink)
                    Text(loc(level.title)).font(.text(14)).foregroundStyle(p.quiet)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(verbatim: "\(puzzle.moves)").font(.display(36)).foregroundStyle(p.ink)
                    Text("dobleces · objetivo \(level.par)").font(.text(12)).foregroundStyle(p.quiet)
                }
            }
            .padding(.top, 12)
        } else if let number = model.preparingLevel {
            VStack(alignment: .leading, spacing: 2) {
                Text("Nivel \(number)").font(.display(36)).foregroundStyle(p.ink)
                Text("Preparando la hoja…").font(.text(14)).foregroundStyle(p.quiet)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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
            VStack(spacing: 8) {
                // Alto fijo: si el texto pasa a dos líneas a mitad de un doblez, la hoja no se mueve.
                Text(puzzleMessage(state, level))
                    .font(.text(16, .medium))
                    .foregroundStyle(p.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2).minimumScaleFactor(0.8)
                    .frame(height: 42)
                HStack(spacing: 8) {
                    if HintAds.isAvailable {
                        HintButton(enabled: state.phase == .playing && model.hint == nil && model.hintStatus != .loading, action: model.requestHint)
                    }
                    ToolButton(title: "Deshacer", icon: "arrow.uturn.backward", enabled: model.undoCount > 0 && state.phase == .playing, action: model.undo)
                    ToolButton(title: "Repetir", icon: "arrow.counterclockwise", action: model.restart)
                    if model.isEndless {
                        ToolButton(title: "Inicio", icon: "house.fill", action: onExit)
                    } else {
                        ToolButton(title: "Niveles", icon: "square.grid.3x3.fill", action: onExit)
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.bottom, 8)
        } else {
            Text(hint)
                .font(.text(17, .medium))
                .foregroundStyle(p.ink)
                .multilineTextAlignment(.center)
                .frame(height: 56)
                .animation(.easeInOut(duration: 0.3), value: hint)
        }
    }

    private func puzzleMessage(_ state: GameState, _ level: PuzzleLevel) -> String {
        if let hint = model.hint {
            let moving = state.hasMovingHoles
            if state.drag == nil {
                return moving
                    ? String(localized: "Arrastra del 1 al 2 y suelta cuando los huecos se iluminen")
                    : String(localized: "Pon el dedo en el 1 y arrástralo hasta el 2")
            }
            if hint.isReady(model.preview(state)) { return String(localized: "¡Ahora suelta!") }
            return moving ? String(localized: "Suelta cuando los huecos se iluminen") : String(localized: "Sigue hasta el 2")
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
    private func overlays(_ now: TimeInterval) -> some View {
        if let state = model.state {
            // El vitral terminado se ve entero un momento antes de que salga el resultado.
            let admire = state.isGlass ? 1.5 : 0
            let sinceEnd = now - model.foldTime
            if state.phase == .paused {
                Overlay(opacity: 0.94) {
                    VStack(spacing: 12) {
                        Text("Pausa").font(.display(48)).foregroundStyle(p.ink).padding(.bottom, 16)
                        PillButton(title: "Continuar", icon: "play.fill", action: model.resume)
                        PillButton(title: "Reiniciar", icon: "arrow.counterclockwise", primary: false, action: model.restart)
                        PillButton(title: "Salir", icon: "house.fill", primary: false, action: onExit)
                    }
                }
            } else if state.phase == .finished && sinceEnd >= admire {
                Group {
                    if let puzzle = state.puzzle, let level = model.level(for: state) {
                        PuzzleResultView(
                            store: model.store, level: level, progress: puzzle, endless: model.isEndless,
                            // Tras la última hoja de los capítulos, el juego sigue en Sin fin.
                            onNext: { if !model.nextPuzzleLevel() { model.newEndless() } },
                            onRetry: model.restart,
                            onLevels: onExit
                        )
                    } else {
                        ResultView(store: model.store, state: state, result: model.result, onAgain: model.restart, onHome: onExit)
                    }
                }
                .transition(.opacity)
                .opacity(state.isGlass ? clamp01((sinceEnd - admire) / 0.4) : 1)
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
            let demo = hintDemo()
            let visuals = makeVisuals(demo)
            let shown = demo?.state ?? state
            let preview = model.preview(shown)
            let config = model.config
            // El dibujo sobresale un poco para no cortar las marcas que quedan junto al borde.
            let bleed: CGFloat = 20
            Canvas { ctx, _ in
                var inner = ctx
                inner.translateBy(x: bleed, y: bleed)
                SheetRenderer.draw(inner, state: shown, preview: preview, visuals: visuals, palette: p, rect: rect, config: config)
            }
            .padding(-bleed)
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

    private struct HintDemo {
        let state: GameState
        let finger: Vec2
        let alpha: Float
    }

    /// Con una pista a la vista y sin el dedo en la hoja, la hoja enseña el doblez ella sola, en bucle:
    /// el dedo se posa en el 1, dobla hasta el 2, espera un momento y la hoja vuelve a su sitio.
    private func hintDemo() -> HintDemo? {
        guard let gesture = model.hint?.gesture, state.phase == .playing, state.drag == nil else { return nil }
        let release = 2.2
        let t: Double
        if state.hasMovingHoles {
            // Los huecos pasan por su sitio cada media vuelta: el dedo se levanta justo entonces.
            let half = Double(model.config.swayPeriodMs) / 2000
            t = (Double(state.elapsedMs) / 1000 + release).truncatingRemainder(dividingBy: half)
        } else {
            t = max(0, now - model.hintStart).truncatingRemainder(dividingBy: 3.6)
        }
        // La primera vuelta empieza desde el principio.
        guard now - t >= model.hintStart else { return nil }
        let folded = t < release ? easeInOut((t - 0.4) / 1.1) : 1 - easeInOut((t - release - 0.3) / 0.3)
        let finger = lerp(gesture.grab, gesture.to, Float(folded))
        var demo = state
        demo.drag = Fold(grab: gesture.grab, to: finger)
        let alpha = clamp01(t / 0.3) * (1 - clamp01((t - release) / 0.2))
        return HintDemo(state: demo, finger: finger, alpha: Float(alpha))
    }

    private func makeVisuals(_ demo: HintDemo?) -> SheetVisuals {
        let hasOutcome = state.lastOutcome != nil
        let sinceFold = now - model.foldTime
        // La solapa se queda doblada 0,11 s y se despliega en 0,22 s.
        let foldK: Double = hasOutcome ? (sinceFold < 0.11 ? 1 : 1 - easeInOut((sinceFold - 0.11) / 0.22)) : 0
        let burst: Double = hasOutcome ? clamp01(sinceFold / 0.8) : 1
        let delay = state.foldCount > 0 ? 0.26 : 0
        let appear = easeOut((now - model.layoutTime - delay) / 0.32)

        // Dedo fantasma: antes del primer doblez de la primera partida, y en la primera hoja de puzle.
        let firstPuzzle = state.puzzle.map { $0.levelIndex == 0 && $0.moves == 0 && !model.isEndless } ?? false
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
        if model.hint != nil {
            ghost = demo?.finger
            ghostAlpha = demo?.alpha ?? 0
        }
        return SheetVisuals(foldK: Float(foldK), burst: Float(burst), appear: Float(appear), ghost: ghost, ghostAlpha: ghostAlpha,
                            hint: model.hint?.gesture, hintDragging: state.drag != nil)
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
                PillButton(title: "Otra vez", icon: "arrow.counterclockwise", action: onAgain).padding(.top, 28)
                PillButton(title: "Inicio", icon: "house.fill", primary: false, action: onHome).padding(.top, 12)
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
    let endless: Bool
    let onNext: () -> Void
    let onRetry: () -> Void
    let onLevels: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        Overlay(opacity: level.colors.isEmpty ? 0.88 : 0.82) {
            VStack(spacing: 0) {
                Praise(store: store, perfect: progress.stars == 3).padding(.bottom, 12)
                (endless ? Text("Nivel \(level.number) resuelto") : Text("Puzle \(level.number) resuelto")).font(.text(15, .medium)).foregroundStyle(p.quiet)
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
                    if !endless && Puzzle.endsChapter(progress.levelIndex) {
                        Text("Capítulo completo").font(.text(18, .medium)).foregroundStyle(p.accent)
                    }
                    if !endless && progress.levelIndex == Puzzle.levels.count - 1 {
                        PillButton(title: "Seguir en Sin fin", icon: "infinity", action: onNext)
                    } else {
                        PillButton(title: "Siguiente", icon: "arrow.right", action: onNext)
                    }
                }
                .padding(.top, 36)
                HStack(spacing: 12) {
                    PillButton(title: "Repetir", icon: "arrow.counterclockwise", primary: false, action: onRetry)
                    if endless {
                        PillButton(title: "Inicio", icon: "house.fill", primary: false, action: onLevels)
                    } else {
                        PillButton(title: "Niveles", icon: "square.grid.3x3.fill", primary: false, action: onLevels)
                    }
                }
                .frame(maxWidth: PillButton.maxWidth)
                .padding(.top, 12)
            }
        }
    }
}
