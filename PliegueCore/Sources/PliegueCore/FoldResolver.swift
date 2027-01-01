/// Resultado de aplicar un doblez a la hoja, sin cambiar el estado. Lo usan la vista previa y la confirmación.
public struct FoldResolution: Equatable {
    public let matches: [Match]
    public let stained: Bool
}

public enum FoldResolver {

    public static func resolve(
        dots: [InkDot],
        holes: [Hole],
        stains: [Stain],
        fold: Fold,
        perfectRatio: Float
    ) -> FoldResolution {
        let flapDots = dots.filter { FoldMath.isOnFlap($0.pos, fold) }
        let landings = flapDots.map { ($0, FoldMath.reflect($0.pos, fold)) }
        // Solo reciben puntos los huecos de la parte fija de la hoja.
        let freeHoles = holes.filter { !FoldMath.isOnFlap($0.pos, fold) }

        var candidates: [(dot: InkDot, landing: Vec2, hole: Hole, distance: Float)] = []
        for (dot, landing) in landings {
            for hole in freeHoles where hole.color == dot.color {
                let d = landing.distance(to: hole.pos)
                if d <= hole.radius { candidates.append((dot, landing, hole, d)) }
            }
        }
        candidates.sort { $0.distance < $1.distance }

        // Asignación voraz: cada punto y cada hueco se usan una sola vez, primero los más cercanos.
        var usedDots = Set<Int>()
        var usedHoles = Set<Int>()
        var matches: [Match] = []
        for c in candidates where !usedDots.contains(c.dot.id) && !usedHoles.contains(c.hole.id) {
            usedDots.insert(c.dot.id)
            usedHoles.insert(c.hole.id)
            matches.append(Match(dot: c.dot, hole: c.hole, landing: c.landing, perfect: c.distance <= c.hole.radius * perfectRatio))
        }

        let stained = landings.contains { dot, landing in
            !usedDots.contains(dot.id) && stains.contains { landing.distance(to: $0.pos) <= $0.radius }
        }
        return FoldResolution(matches: matches, stained: stained)
    }
}
