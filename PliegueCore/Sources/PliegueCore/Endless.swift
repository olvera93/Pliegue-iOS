/// Modo Sin fin: hojas de puzle que se crean en el teléfono, una detrás de otra y sin límite.
/// El nivel 57 es la misma hoja para todo el mundo, porque el número del nivel es la semilla.
/// Cada hoja se construye a partir de sus dobleces, así que siempre tiene solución, y solo se acepta
/// si el resolvedor confirma que no se puede hacer en menos.
public enum Endless {

    /// Lo que distingue a cada hoja. Van en ciclos de diez: una calmada al empezar y la más difícil al final.
    private enum Kind {
        case calm, plain, stains, moving, small, smallStains, big
    }
    private static let cycle: [Kind] = [.calm, .plain, .stains, .moving, .plain, .small, .stains, .moving, .smallStains, .big]

    private struct Recipe {
        var folds: Int
        var stains = 0
        var moving = 0
        var holeRadius = Puzzle.holeRadius
        /// Doblar siempre lo que más encaja no debe dar tres estrellas.
        var tricky = false
    }

    public static func level(_ number: Int) -> PuzzleLevel {
        let number = max(1, number)
        let slot = (number - 1) % cycle.count
        let kind = cycle[slot]
        let recipe = recipe(kind, tier: (number - 1) / cycle.count, late: slot >= 5)
        var random = SeededRandom(seed: Int64(truncatingIfNeeded: number) &* 7_919 &+ 2_027)
        while true {
            guard let sheet = Sheet.attempt(recipe, &random) else { continue }
            let (title, hint) = words(kind, movingHoles: sheet.motions.count)
            return PuzzleLevel(number: number, title: title, hint: hint, par: recipe.folds,
                               dots: sheet.dots, holes: sheet.holes, stains: sheet.stains,
                               holeRadius: recipe.holeRadius, motions: sheet.motions)
        }
    }

    /// La dificultad sube durante 30 niveles y luego se queda en la de los últimos capítulos.
    private static func recipe(_ kind: Kind, tier: Int, late: Bool) -> Recipe {
        let base = [2, 3, 3][safe: tier] ?? 4
        var r = Recipe(folds: base, tricky: tier > 0)
        let more = late && tier > 0 ? 2 : 1
        switch kind {
        case .calm: r.folds = max(2, base - 1); r.tricky = false
        case .plain: break
        case .stains: r.stains = more
        case .moving: r.moving = more
        case .small: r.holeRadius = 0.06
        case .smallStains: r.holeRadius = 0.06; r.stains = 1
        case .big: r.folds = base + 1; r.stains = tier > 1 ? 1 : 0
        }
        return r
    }

    private static func words(_ kind: Kind, movingHoles: Int) -> (title: String, hint: String) {
        switch kind {
        case .calm: return ("Respiro", "Una hoja tranquila para tomar aire")
        case .plain: return ("Hoja lisa", "Antes de doblar, imagina el final")
        case .stains: return ("Con manchas", "Las manchas deciden el orden")
        case .moving:
            return ("En movimiento", movingHoles > 1 ? "Dos huecos se mueven a la vez" : "Un hueco se mueve: suelta cuando pase")
        case .small: return ("Precisión", "Huecos más pequeños: apunta bien")
        case .smallStains: return ("Pulso firme", "Huecos pequeños y una mancha")
        case .big: return ("Hoja grande", "La más difícil de estas diez")
        }
    }

    // MARK: - Construcción

    private struct Sheet {
        var dots: [Vec2] = []
        var holes: [Vec2] = []
        var stains: [Vec2] = []
        var motions: [HoleMotion] = []

        private static let margin: Float = 0.09
        private static let gap: Float = 0.2
        private static let stainRadius = GameConfig().stainRadius

        /// Un intento: elige los dobleces, pone puntos en cada solapa y huecos en sus reflejos.
        /// Devuelve nil si algo no cabe, si los dobleces se estorban o si la hoja sale más fácil de lo pedido.
        static func attempt(_ recipe: Recipe, _ random: inout SeededRandom) -> Sheet? {
            guard let folds = randomFolds(recipe.folds, &random) else { return nil }
            let groups = groupSizes(recipe.folds, &random)
            var sheet = Sheet()
            var owner: [Int] = []
            // Primero los grupos grandes, que son los que más sitio necesitan.
            for k in groups.indices.sorted(by: { (groups[$0], $1) > (groups[$1], $0) }) {
                guard sheet.place(groups[k], on: folds[k], &random) else { return nil }
                owner += Array(repeating: k, count: groups[k])
            }
            guard sheet.addStains(recipe, folds, owner, &random) else { return nil }
            guard sheet.isSolved(by: folds, groups, recipe.holeRadius) else { return nil }
            guard sheet.needs(recipe) else { return nil }
            guard sheet.addMotions(recipe, &random) else { return nil }
            return sheet
        }

        /// Dobleces con direcciones distintas entre sí, para que cada uno se note.
        private static func randomFolds(_ count: Int, _ random: inout SeededRandom) -> [Fold]? {
            var folds: [Fold] = []
            for _ in 0..<count {
                let middle = Vec2(random.between(0.3, 0.7), random.between(0.4, 1.1))
                let n = direction(&random)
                for other in folds {
                    let m = FoldMath.normal(other)
                    if abs(n.x * m.y - n.y * m.x) < 0.31 { return nil }
                }
                folds.append(Fold(grab: middle - n * 0.3, to: middle + n * 0.3))
            }
            return folds
        }

        /// Vector unitario al azar, sin senos ni cosenos para que salga igual en cualquier iPhone.
        private static func direction(_ random: inout SeededRandom) -> Vec2 {
            while true {
                let v = Vec2(random.between(-1, 1), random.between(-1, 1))
                let length = v.length
                if length > 0.1 && length <= 1 { return v * (1 / length) }
            }
        }

        /// Cuántos puntos encaja cada doblez: de uno a tres, nunca más de nueve en total.
        private static func groupSizes(_ folds: Int, _ random: inout SeededRandom) -> [Int] {
            var sizes = Array(repeating: 1, count: folds)
            var extra = random.nextInt(1, min(9 - folds, folds) + 1)
            while extra > 0 {
                let k = random.nextInt(folds)
                if sizes[k] < 3 {
                    sizes[k] += 1
                    extra -= 1
                }
            }
            return sizes
        }

        private mutating func place(_ count: Int, on fold: Fold, _ random: inout SeededRandom) -> Bool {
            var placed = 0
            for _ in 0..<60 where placed < count {
                let dot = Sheet.rounded(Vec2(random.between(Sheet.margin, 1 - Sheet.margin),
                                             random.between(Sheet.margin, Puzzle.aspect - Sheet.margin)))
                guard FoldMath.isOnFlap(dot, fold) else { continue }
                let hole = Sheet.rounded(FoldMath.reflect(dot, fold))
                guard FoldMath.isInsideSheet(hole, Puzzle.aspect, margin: Sheet.margin), dot.distance(to: hole) > Sheet.gap + 0.03 else { continue }
                guard (dots + holes).allSatisfy({ $0.distance(to: dot) > Sheet.gap && $0.distance(to: hole) > Sheet.gap }) else { continue }
                dots.append(dot)
                holes.append(hole)
                placed += 1
            }
            return placed == count
        }

        /// Cada mancha impide hacer un doblez antes que otro: está donde caería un punto que aún sigue ahí.
        private mutating func addStains(_ recipe: Recipe, _ folds: [Fold], _ owner: [Int], _ random: inout SeededRandom) -> Bool {
            for _ in 0..<recipe.stains {
                let late = random.nextInt(1, folds.count)
                let early = random.nextInt(late)
                let spots = dots.indices.filter { owner[$0] == early && FoldMath.isOnFlap(dots[$0], folds[late]) }
                    .map { Sheet.rounded(FoldMath.reflect(dots[$0], folds[late])) }
                let radius = Sheet.stainRadius
                let free = spots.first { spot in
                    FoldMath.isInsideSheet(spot, Puzzle.aspect, margin: Sheet.margin + 0.01)
                        && holes.allSatisfy { $0.distance(to: spot) > Puzzle.holeRadius + radius + 0.03 }
                        && dots.allSatisfy { $0.distance(to: spot) > radius + 0.08 }
                        && stains.allSatisfy { $0.distance(to: spot) > 2 * radius + 0.03 }
                }
                guard let free else { return false }
                stains.append(free)
            }
            return true
        }

        private func pieces(_ holeRadius: Float) -> (dots: [InkDot], holes: [Hole], stains: [Stain]) {
            (dots.enumerated().map { InkDot(id: $0.offset + 1, pos: $0.element) },
             holes.enumerated().map { Hole(id: dots.count + $0.offset + 1, pos: $0.element, radius: holeRadius) },
             stains.enumerated().map { Stain(id: 2 * dots.count + $0.offset + 1, pos: $0.element, radius: Sheet.stainRadius) })
        }

        /// Los dobleces elegidos, en orden, encajan cada uno su grupo.
        private func isSolved(by folds: [Fold], _ groups: [Int], _ holeRadius: Float) -> Bool {
            var (dots, holes, stains) = pieces(holeRadius)
            for (fold, count) in zip(folds, groups) {
                let res = FoldResolver.resolve(dots: dots, holes: holes, stains: stains, fold: fold, perfectRatio: 0)
                if res.stained || res.matches.count != count { return false }
                dots.removeAll { d in res.matches.contains { $0.dot.id == d.id } }
                holes.removeAll { h in res.matches.contains { $0.hole.id == h.id } }
            }
            return dots.isEmpty
        }

        /// No se puede en menos dobleces y, si se pide, lo evidente no da tres estrellas.
        private func needs(_ recipe: Recipe) -> Bool {
            let (dots, holes, stains) = pieces(recipe.holeRadius)
            if recipe.tricky, let greedy = PuzzleSolver.greedyFolds(dots: dots, holes: holes, stains: stains), greedy <= recipe.folds { return false }
            return !PuzzleSolver.isSolvable(dots: dots, holes: holes, stains: stains, within: recipe.folds - 1)
        }

        /// Huecos que van y vienen sin salirse ni tocar nada. Todos comparten ritmo, como en los capítulos.
        private mutating func addMotions(_ recipe: Recipe, _ random: inout SeededRandom) -> Bool {
            let r = recipe.holeRadius
            for _ in 0..<60 where motions.count < recipe.moving {
                let hole = random.nextInt(holes.count)
                if motions.contains(where: { $0.hole == hole }) { continue }
                let by = Sheet.rounded(Sheet.direction(&random) * random.between(0.18, 0.24))
                let clear = (-10...10).allSatisfy { step in
                    let k = Float(step) / 10
                    let pos = holes[hole] + by * k
                    guard FoldMath.isInsideSheet(pos, Puzzle.aspect, margin: Sheet.margin) else { return false }
                    let others = holes.indices.filter { $0 != hole }.map { i -> Vec2 in
                        guard let m = motions.first(where: { $0.hole == i }) else { return holes[i] }
                        return holes[i] + m.by * k
                    }
                    return others.allSatisfy { $0.distance(to: pos) > 2 * r + 0.01 }
                        && dots.allSatisfy { $0.distance(to: pos) > r + 0.045 }
                        && stains.allSatisfy { $0.distance(to: pos) > r + Sheet.stainRadius + 0.01 }
                }
                if clear { motions.append(HoleMotion(hole: hole, by: by)) }
            }
            return motions.count == recipe.moving
        }

        private static func rounded(_ v: Vec2) -> Vec2 {
            Vec2((v.x * 1000).rounded() / 1000, (v.y * 1000).rounded() / 1000)
        }
    }
}

private extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}
