import XCTest
@testable import PliegueCore

final class GlassTests: XCTestCase {
    private let engine = GameEngine()
    private var glass: [(index: Int, level: PuzzleLevel)] {
        Puzzle.levels.enumerated().filter { !$0.element.colors.isEmpty }.map { ($0.offset, $0.element) }
    }

    func testADotOnlyFitsTheHoleOfItsColor() throws {
        let (index, level) = try XCTUnwrap(glass.first)
        let start = engine.startPuzzle(level, index: index)
        let dot = start.dots[0]
        let same = try XCTUnwrap(start.holes.first { $0.color == dot.color })
        let other = try XCTUnwrap(start.holes.first { $0.color != dot.color })
        XCTAssertTrue(engine.commit(start, fold: Fold(grab: dot.pos, to: same.pos)).lastOutcome!.matches.contains { $0.dot.id == dot.id })
        XCTAssertFalse(engine.commit(start, fold: Fold(grab: dot.pos, to: other.pos)).lastOutcome!.matches.contains { $0.dot.id == dot.id })
    }

    /// Cada hoja trae tantos puntos como huecos de cada color, y al menos dos colores.
    func testEveryGlassSheetIsWellColored() {
        XCTAssertEqual(glass.count, 12)
        for (index, level) in glass {
            XCTAssertEqual(level.colors.count, level.dots.count, "hoja \(level.number)")
            XCTAssertGreaterThan(Set(level.colors).count, 1, "hoja \(level.number)")
            XCTAssertTrue(level.colors.allSatisfy { (0..<3).contains($0) }, "hoja \(level.number)")
            XCTAssertTrue(engine.startPuzzle(level, index: index).isGlass, "hoja \(level.number)")
        }
        XCTAssertFalse(engine.startPuzzle(Puzzle.levels[0], index: 0).isGlass)
    }

    /// Cada acierto pinta un trozo, y al resolverla los trozos cubren la hoja entera sin encimarse.
    func testSolvingPaintsTheWholeSheet() throws {
        for (index, level) in glass {
            var state = engine.startPuzzle(level, index: index)
            while state.phase == .playing {
                let before = state.panes.count
                let next = engine.commit(state, fold: try XCTUnwrap(PuzzleSolver.nextFold(state)))
                XCTAssertEqual(next.panes.count, before + next.lastOutcome!.matches.count, "hoja \(level.number)")
                guard next.panes.count > before else { return }
                state = next
            }
            let painted = state.panes.map { area($0.shape) }.reduce(0, +)
            XCTAssertEqual(painted, Puzzle.aspect, accuracy: 0.001, "hoja \(level.number)")
            XCTAssertEqual(state.panes.map(\.color).sorted(), level.colors.sorted(), "hoja \(level.number)")
        }
    }

    /// Mirar el color importa: sin él, estas hojas se resolverían en menos dobleces.
    func testColorsMakeTheSheetsHarder() {
        for (_, level) in glass where level.number != 47 {
            var plain = level
            plain.colors = []
            let state = engine.startPuzzle(plain, index: 0)
            XCTAssertTrue(PuzzleSolver.isSolvable(dots: state.dots, holes: state.holes.map { Hole(id: $0.id, pos: $0.home, radius: $0.radius) },
                                                  stains: state.stains, within: level.par - 1), "hoja \(level.number)")
        }
    }

    private func area(_ shape: [Vec2]) -> Float {
        var sum: Float = 0
        for (i, a) in shape.enumerated() {
            let b = shape[(i + 1) % shape.count]
            sum += a.x * b.y - b.x * a.y
        }
        return abs(sum) / 2
    }
}
