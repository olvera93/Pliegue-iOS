/// Una hoja del modo Puzle, en unidades de hoja con proporción `Puzzle.aspect`.
public struct PuzzleLevel {
    public let number: Int
    public let title: String
    public let hint: String
    /// Mínimo de dobleces para resolverla: tres estrellas.
    public let par: Int
    public let dots: [Vec2]
    public let holes: [Vec2]
    public let stains: [Vec2]
}

public enum Puzzle {
    /// Todas las hojas del modo Puzle tienen la misma proporción (alto / ancho).
    public static let aspect: Float = 1.5
    public static let holeRadius: Float = 0.085
    public static let chapterName = "Capítulo 1 · Papel"

    public static var levels: [PuzzleLevel] { Chapter1.levels }
    public static var maxStars: Int { levels.count * 3 }

    /// Tres estrellas con el mínimo de dobleces, dos con uno más, una en cualquier otro caso.
    public static func stars(moves: Int, par: Int) -> Int {
        if moves <= par { return 3 }
        if moves == par + 1 { return 2 }
        return 1
    }
}
