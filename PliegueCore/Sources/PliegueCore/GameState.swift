public struct InkDot: Equatable, Hashable {
    public let id: Int
    public var pos: Vec2
    /// En las hojas de vidrio, el color: solo entra en un hueco igual. Nil en las de papel.
    public var color: Int? = nil
}

/// Vaivén de un hueco del modo Puzle alrededor de su sitio.
public struct Sway: Equatable {
    public let home: Vec2
    public let by: Vec2
}

public struct Hole: Equatable {
    public let id: Int
    public var pos: Vec2
    public var radius: Float
    /// Velocidad en unidades de hoja por segundo; cero si el hueco no deriva.
    public var drift: Vec2 = .zero
    public var sway: Sway? = nil
    public var color: Int? = nil

    /// Su sitio en la hoja, aunque ahora mismo esté en otro punto del vaivén.
    public var home: Vec2 { sway?.home ?? pos }
}

/// Trozo de vidrio pintado: la zona de la hoja que queda más cerca del hueco que se llenó que de
/// cualquier otro. Cuando se llenan todos, los trozos cubren la hoja entera y forman un vitral.
public struct Pane: Equatable {
    public let color: Int
    public let center: Vec2
    public let shape: [Vec2]
}

public struct Stain: Equatable {
    public let id: Int
    public var pos: Vec2
    public var radius: Float
}

/// Un doblez: el punto agarrado en el borde (`grab`) se lleva hasta `to`. El pliegue es la mediatriz de ambos.
public struct Fold: Equatable {
    public var grab: Vec2
    public var to: Vec2

    public init(grab: Vec2, to: Vec2) {
        self.grab = grab
        self.to = to
    }
}

/// Marca visible que deja cada doblez sobre la hoja.
public struct Crease: Equatable {
    public var a: Vec2
    public var b: Vec2
}

public struct Match: Equatable {
    public let dot: InkDot
    public let hole: Hole
    public let landing: Vec2
    public let perfect: Bool
}

public struct FoldOutcome: Equatable {
    public let fold: Fold
    public let matches: [Match]
    public let stained: Bool
    public let points: Int
    /// Multiplicador de racha que se aplicó a este doblez.
    public let multiplier: Float

    public var perfects: Int { matches.filter(\.perfect).count }
}

public enum Phase: Equatable {
    /// Hoja lista; el reloj arranca con el primer doblez.
    case ready
    case playing
    case paused
    case finished
}

public struct PuzzleProgress: Equatable {
    public var levelIndex: Int
    public var par: Int
    /// Dobleces que encajaron al menos un punto. Los que no encajan nada no cuentan.
    public var moves: Int = 0
    /// 0 mientras la hoja no está resuelta.
    public var stars: Int = 0
}

public struct GameState: Equatable {
    public var hasMovingHoles: Bool { holes.contains { $0.sway != nil } }
    public var isGlass: Bool { !panes.isEmpty || holes.contains { $0.color != nil } }

    public var phase: Phase
    public var aspect: Float
    public var seed: Int64
    public var daily: Bool
    public var elapsedMs: Int64 = 0
    public var durationMs: Int64
    public var score: Int = 0
    /// Dobleces seguidos que encajaron al menos un punto sin tocar una mancha.
    public var streak: Int = 0
    public var dots: [InkDot] = []
    public var holes: [Hole] = []
    public var stains: [Stain] = []
    public var creases: [Crease] = []
    /// Trozos ya pintados de una hoja de vidrio, en el orden en que se llenaron sus huecos.
    public var panes: [Pane] = []
    /// Gesto en curso, o nil si no hay ninguno.
    public var drag: Fold? = nil
    public var lastOutcome: FoldOutcome? = nil
    /// Cuenta los dobleces confirmados; la interfaz la usa para lanzar animaciones.
    public var foldCount: Int = 0
    /// Cambia cada vez que aparece una disposición nueva de puntos y huecos.
    public var layoutId: Int = 0
    public var stageIndex: Int = 0
    public var idleMs: Int64 = 0
    public var bestFoldPoints: Int = 0
    public var matchedTotal: Int = 0
    public var perfectTotal: Int = 0
    public var pausedFrom: Phase? = nil
    public var nextId: Int = 1
    /// Solo en el modo Puzle: sin reloj, cuenta dobleces y estrellas.
    public var puzzle: PuzzleProgress? = nil

    public var remainingMs: Int64 { max(0, durationMs - elapsedMs) }
    public var timeFraction: Float { Float(remainingMs) / Float(durationMs) }
}

public enum GameEvent: Equatable {
    case folded
    case matched(count: Int, perfects: Int)
    case stained
    case previewHit
    case finished
}
