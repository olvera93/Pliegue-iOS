/// Vaivén de un hueco: va y viene en línea recta, `by` a cada lado de su sitio.
public struct HoleMotion: Sendable {
    /// Posición del hueco en `PuzzleLevel.holes`.
    public let hole: Int
    public let by: Vec2
}

/// Una hoja del modo Puzle, en unidades de hoja con proporción `Puzzle.aspect`.
public struct PuzzleLevel: Sendable {
    public let number: Int
    public let title: String
    public let hint: String
    /// Mínimo de dobleces para resolverla: tres estrellas.
    public let par: Int
    public let dots: [Vec2]
    public let holes: [Vec2]
    public let stains: [Vec2]
    /// Más pequeño en las hojas de precisión.
    public var holeRadius: Float = Puzzle.holeRadius
    /// Huecos que se mueven. Todos van al mismo ritmo y pasan por su sitio a la vez, así que siempre
    /// hay un momento en que la hoja se resuelve en `par` dobleces.
    public var motions: [HoleMotion] = []
    /// En las hojas de vidrio, el color de cada punto y del hueco que ocupa su mismo lugar en la lista.
    public var colors: [Int] = []
}

/// Un tramo de hojas seguidas. `range` apunta a `Puzzle.levels`, porque las estrellas se guardan por
/// posición en esa lista: los capítulos nuevos van siempre al final.
public struct PuzzleChapter {
    public let name: String
    public let range: Range<Int>
}

public enum Puzzle {
    /// Todas las hojas del modo Puzle tienen la misma proporción (alto / ancho).
    public static let aspect: Float = 1.5
    public static let holeRadius: Float = 0.085

    public static let levels: [PuzzleLevel] = Chapter1.levels + Chapter2.levels + Chapter3.levels + Chapter4.levels
    public static let chapters: [PuzzleChapter] = [
        PuzzleChapter(name: "Capítulo 1 · Papel", range: 0..<12),
        PuzzleChapter(name: "Capítulo 2 · Cartón", range: 12..<24),
        PuzzleChapter(name: "Capítulo 3 · Seda", range: 24..<36),
        PuzzleChapter(name: "Capítulo 4 · Vidrio", range: 36..<48),
    ]
    public static var maxStars: Int { levels.count * 3 }

    /// Indica si la hoja es la última de su capítulo.
    public static func endsChapter(_ levelIndex: Int) -> Bool {
        chapters.contains { $0.range.upperBound == levelIndex + 1 }
    }

    /// Tres estrellas con el mínimo de dobleces, dos con uno más, una en cualquier otro caso.
    public static func stars(moves: Int, par: Int) -> Int {
        if moves <= par { return 3 }
        if moves == par + 1 { return 2 }
        return 1
    }
}
