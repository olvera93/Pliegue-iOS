/// Todos los números ajustables del juego, en unidades de hoja (ancho = 1).
/// En un teléfono típico, 0,1 unidades son unos 36 puntos.
public struct GameConfig: Equatable {
    public var durationMs: Int64 = 45_000
    public var dotRadius: Float = 0.04
    public var stainRadius: Float = 0.075
    /// Distancia máxima al borde para poder agarrar la hoja.
    public var edgeGrab: Float = 0.09
    /// Por debajo de esta distancia entre agarre y dedo, el gesto se cancela.
    public var minDrag: Float = 0.06
    /// Margen interior donde pueden aparecer puntos y huecos.
    public var margin: Float = 0.09
    /// Un punto que cae a menos de esta fracción del radio es Perfecto.
    public var perfectRatio: Float = 0.35
    public var idleRenewMs: Int64 = 8_000
    public var maxCreases: Int = 40
    /// Lo que tarda un hueco del modo Puzle en ir y volver.
    public var swayPeriodMs: Int64 = 6_000
    public var stages: [Stage] = [
        Stage(startMs: 0, minDots: 1, maxDots: 1, holeRadius: 0.095, stains: 0, drift: 0),
        Stage(startMs: 10_000, minDots: 2, maxDots: 2, holeRadius: 0.088, stains: 0, drift: 0),
        Stage(startMs: 20_000, minDots: 2, maxDots: 3, holeRadius: 0.08, stains: 1, drift: 0),
        Stage(startMs: 32_000, minDots: 3, maxDots: 3, holeRadius: 0.075, stains: 2, drift: 0.018),
    ]

    public init() {}

    public func stageIndex(at elapsedMs: Int64) -> Int {
        max(0, stages.lastIndex { elapsedMs >= $0.startMs } ?? 0)
    }
}

public struct Stage: Equatable {
    public var startMs: Int64
    public var minDots: Int
    public var maxDots: Int
    public var holeRadius: Float
    public var stains: Int
    /// Velocidad de deriva de los huecos, en unidades de hoja por segundo.
    public var drift: Float
}
