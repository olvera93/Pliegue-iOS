/// Lo que enseña una pista: de qué punto del borde agarrar, hasta dónde llevar el dedo y qué puntos encajan.
public struct Hint: Equatable {
    public let gesture: Fold
    public let dotIds: Set<Int>

    /// Distancia al destino a la que el doblez se ajusta solo al de la pista.
    public static let reach: Float = 0.07

    /// Quien sigue la pista no debe fallar por unos milímetros: un toque cerca del agarre cuenta como
    /// el agarre exacto, y con el dedo cerca del destino el doblez es exactamente el de la pista.
    public func guidedGrab(_ p: Vec2) -> Vec2 { p.distance(to: gesture.grab) <= 0.1 ? gesture.grab : p }

    public func guided(_ drag: Fold) -> Fold {
        drag.grab == gesture.grab && drag.to.distance(to: gesture.to) <= Hint.reach ? gesture : drag
    }

    /// Verdadero si, soltando ahora, encajan los puntos de la pista.
    public func isReady(_ preview: FoldResolution?) -> Bool {
        guard let preview, !preview.stained else { return false }
        return dotIds.isSubset(of: preview.matches.map(\.dot.id))
    }
}

/// Busca el siguiente doblez de la solución más corta. Lo usa el botón de pista del modo Puzle.
public enum PuzzleSolver {
    /// La pista para el estado actual, o nil si ya no hay salida.
    public static func hint(_ state: GameState) -> Hint? {
        guard let fold = nextFold(state) else { return nil }
        let res = FoldResolver.resolve(dots: state.dots, holes: atHome(state.holes), stains: state.stains, fold: fold, perfectRatio: 0)
        return Hint(gesture: gesture(for: fold, in: state), dotIds: Set(res.matches.map(\.dot.id)))
    }

    /// El mismo pliegue, hecho como lo hace el jugador: desde el borde. Entre los puntos del borde de la
    /// solapa elige uno próximo al punto que se mueve, con destino dentro de la hoja, recorrido suficiente y
    /// lejos de puntos y huecos, para que las marcas no se tapen.
    static func gesture(for fold: Fold, in state: GameState) -> Fold {
        let marks = state.dots.map(\.pos) + state.holes.map(\.home)
        let steps = 48
        var best = fold
        var bestScore = -Float.infinity
        for inset in [Float(0.03), 0.08] {
            let (w, h) = (1 - 2 * inset, state.aspect - 2 * inset)
            for i in 0...steps {
                let u = Float(i) / Float(steps)
                for grab in [Vec2(inset, inset + h * u), Vec2(1 - inset, inset + h * u),
                             Vec2(inset + w * u, inset), Vec2(inset + w * u, state.aspect - inset)] {
                    guard FoldMath.isOnFlap(grab, fold) else { continue }
                    let to = FoldMath.reflect(grab, fold)
                    let comfy = Vec2(min(max(to.x, 0.05), 0.95), min(max(to.y, 0.05), state.aspect - 0.05))
                    let clear = marks.map { min($0.distance(to: grab), $0.distance(to: to)) }.min() ?? 1
                    let score = 4 * min(grab.distance(to: to), 0.3) + 2 * min(clear, 0.1)
                        - grab.distance(to: fold.grab) - 10 * to.distance(to: comfy)
                    if score > bestScore {
                        bestScore = score
                        best = Fold(grab: grab, to: to)
                    }
                }
            }
        }
        return best
    }

    private static func atHome(_ holes: [Hole]) -> [Hole] {
        holes.map { hole in
            var still = hole
            still.pos = hole.home
            return still
        }
    }

    /// Un doblez que lleva un punto a un hueco y forma parte de una solución mínima desde el estado
    /// actual. Devuelve nil si ya no hay salida: hay que deshacer.
    public static func nextFold(_ state: GameState, limit: Int = 9) -> Fold? {
        guard state.puzzle != nil, state.phase == .playing else { return nil }
        // Se calcula con cada hueco en su sitio, por donde todos pasan a la vez.
        let holes = atHome(state.holes)
        var search = Search(stains: state.stains)
        for depth in 1...limit {
            if let fold = search.fold(dots: state.dots, holes: holes, depth: depth) { return fold }
        }
        return nil
    }

    /// Verdadero si la hoja se puede resolver con ese número de dobleces o menos.
    static func isSolvable(dots: [InkDot], holes: [Hole], stains: [Stain], within depth: Int) -> Bool {
        guard depth > 0 else { return dots.isEmpty }
        var search = Search(stains: stains)
        return search.fold(dots: dots, holes: holes, depth: depth) != nil
    }

    /// Dobleces que gasta quien elige siempre el que más puntos encaja, o nil si se queda sin salida.
    static func greedyFolds(dots: [InkDot], holes: [Hole], stains: [Stain]) -> Int? {
        var (dots, holes, count) = (dots, holes, 0)
        while !dots.isEmpty {
            var best: [Match] = []
            for d in dots {
                for h in holes {
                    let res = FoldResolver.resolve(dots: dots, holes: holes, stains: stains, fold: Fold(grab: d.pos, to: h.pos), perfectRatio: 0)
                    if !res.stained && res.matches.count > best.count { best = res.matches }
                }
            }
            if best.isEmpty { return nil }
            dots.removeAll { d in best.contains { $0.dot.id == d.id } }
            holes.removeAll { h in best.contains { $0.hole.id == h.id } }
            count += 1
        }
        return count
    }

    private struct Search {
        let stains: [Stain]
        /// Por cada grupo de puntos y huecos que quedan, los dobleces con los que ya se sabe que no alcanza.
        var failed: [UInt64: Int] = [:]

        mutating func fold(dots: [InkDot], holes: [Hole], depth: Int) -> Fold? {
            // Los identificadores de una hoja empiezan en 1 y no pasan de 63.
            var key: UInt64 = 0
            for d in dots { key |= 1 << UInt64(d.id) }
            for h in holes { key |= 1 << UInt64(h.id) }
            if let known = failed[key], known >= depth { return nil }

            for d in dots {
                for h in holes {
                    let fold = Fold(grab: d.pos, to: h.pos)
                    let res = FoldResolver.resolve(dots: dots, holes: holes, stains: stains, fold: fold, perfectRatio: 0)
                    if res.stained || res.matches.isEmpty { continue }
                    if res.matches.count == dots.count { return fold }
                    if depth == 1 { continue }
                    let restDots = dots.filter { d in !res.matches.contains { $0.dot.id == d.id } }
                    let restHoles = holes.filter { h in !res.matches.contains { $0.hole.id == h.id } }
                    if self.fold(dots: restDots, holes: restHoles, depth: depth - 1) != nil { return fold }
                }
            }
            failed[key] = depth
            return nil
        }
    }
}
