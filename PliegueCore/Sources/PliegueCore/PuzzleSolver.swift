/// Busca el siguiente doblez de la solución más corta. Lo usa el botón de pista del modo Puzle.
public enum PuzzleSolver {
    /// Un doblez que lleva un punto a un hueco y forma parte de una solución mínima desde el estado
    /// actual. Devuelve nil si ya no hay salida: hay que deshacer.
    public static func nextFold(_ state: GameState, limit: Int = 9) -> Fold? {
        guard state.puzzle != nil, state.phase == .playing else { return nil }
        // Se calcula con cada hueco en su sitio, por donde todos pasan a la vez.
        let holes = state.holes.map { hole in
            var still = hole
            still.pos = hole.home
            return still
        }
        var search = Search(stains: state.stains)
        for depth in 1...limit {
            if let fold = search.fold(dots: state.dots, holes: holes, depth: depth) { return fold }
        }
        return nil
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
