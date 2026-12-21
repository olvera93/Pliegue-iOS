import Foundation

struct Layout {
    let dots: [InkDot]
    let holes: [Hole]
    let stains: [Stain]
    /// Doblez con el que se generó: mete todos los puntos a la vez. Sirve para las pruebas.
    let seedFold: Fold
    let nextId: Int
}

/// Crea disposiciones con un «doblez semilla»: elige un doblez válido al azar, coloca puntos en su solapa
/// y pone cada hueco donde cae el reflejo de un punto. Así siempre existe un doblez que los mete todos.
struct SheetGenerator {
    let config: GameConfig
    private static let attempts = 80

    func generate(stage: Stage, aspect: Float, random: inout SeededRandom, firstId: Int) -> Layout {
        let count = random.nextInt(stage.minDots, stage.maxDots + 1)
        // Si una disposición no sale, se intenta con menos puntos antes de rendirse.
        for n in stride(from: count, through: 1, by: -1) {
            for _ in 0..<Self.attempts {
                if let layout = tryGenerate(count: n, stage: stage, aspect: aspect, random: &random, firstId: firstId) {
                    return layout
                }
            }
        }
        return fallback(stage: stage, aspect: aspect, firstId: firstId)
    }

    private func tryGenerate(count: Int, stage: Stage, aspect: Float, random: inout SeededRandom, firstId: Int) -> Layout? {
        guard let fold = randomFold(aspect: aspect, random: &random) else { return nil }
        let m = config.margin
        let spacing = stage.holeRadius * 2.4

        var dotPositions: [Vec2] = []
        var holePositions: [Vec2] = []
        var tries = 0
        while dotPositions.count < count && tries < 60 {
            tries += 1
            let p = Vec2(random.between(m, 1 - m), random.between(m, aspect - m))
            if !FoldMath.isOnFlap(p, fold) { continue }
            let h = FoldMath.reflect(p, fold)
            if !FoldMath.isInsideSheet(h, aspect, margin: m) { continue }
            // Lejos del pliegue, para que el reflejo no caiga encima de su propio punto.
            if p.distance(to: h) < spacing { continue }
            let all = dotPositions + holePositions
            if all.contains(where: { $0.distance(to: p) < spacing || $0.distance(to: h) < spacing }) { continue }
            dotPositions.append(p)
            holePositions.append(h)
        }
        if dotPositions.count < count { return nil }

        var id = firstId
        var dots: [InkDot] = []
        for p in dotPositions {
            dots.append(InkDot(id: id, pos: p))
            id += 1
        }
        var holes: [Hole] = []
        for pos in holePositions {
            var drift = Vec2.zero
            if stage.drift > 0 {
                let a = random.nextFloat() * 2 * Float.pi
                drift = Vec2(cos(a), sin(a)) * stage.drift
            }
            holes.append(Hole(id: id, pos: pos, radius: stage.holeRadius, drift: drift))
            id += 1
        }

        var stains: [Stain] = []
        var stainTries = 0
        while stains.count < stage.stains && stainTries < 80 {
            stainTries += 1
            let r = config.stainRadius
            let p = Vec2(random.between(m, 1 - m), random.between(m, aspect - m))
            let clearOfHoles = holes.allSatisfy { $0.pos.distance(to: p) > $0.radius + r + 0.04 }
            let clearOfDots = dots.allSatisfy { $0.pos.distance(to: p) > r + 0.08 }
            let clearOfStains = stains.allSatisfy { $0.pos.distance(to: p) > 2 * r + 0.04 }
            if clearOfHoles && clearOfDots && clearOfStains {
                stains.append(Stain(id: id, pos: p, radius: r))
                id += 1
            }
        }
        return Layout(dots: dots, holes: holes, stains: stains, seedFold: fold, nextId: id)
    }

    /// Un doblez desde un punto de un borde hasta un punto interior, con longitud suficiente.
    private func randomFold(aspect: Float, random: inout SeededRandom) -> Fold? {
        let grab: Vec2
        switch random.nextInt(4) {
        case 0: grab = Vec2(0, random.between(0.1, aspect - 0.1))
        case 1: grab = Vec2(1, random.between(0.1, aspect - 0.1))
        case 2: grab = Vec2(random.between(0.1, 0.9), 0)
        default: grab = Vec2(random.between(0.1, 0.9), aspect)
        }
        let to = Vec2(random.between(0.15, 0.85), random.between(0.15, aspect - 0.15))
        let len = grab.distance(to: to)
        if len < 0.35 || len > 1.1 { return nil }
        return Fold(grab: grab, to: to)
    }

    /// Disposición fija de emergencia: un punto y su reflejo. Casi nunca se usa.
    private func fallback(stage: Stage, aspect: Float, firstId: Int) -> Layout {
        let fold = Fold(grab: Vec2(0, aspect / 2), to: Vec2(0.9, aspect / 2))
        let dot = InkDot(id: firstId, pos: Vec2(0.25, aspect / 2))
        let hole = Hole(id: firstId + 1, pos: FoldMath.reflect(dot.pos, fold), radius: stage.holeRadius)
        return Layout(dots: [dot], holes: [hole], stains: [], seedFold: fold, nextId: firstId + 2)
    }
}
