import XCTest
@testable import PliegueCore

final class PuzzleSolverTests: XCTestCase {
    private let engine = GameEngine()

    /// Seguir las pistas desde el principio resuelve cada hoja con tres estrellas.
    func testFollowingHintsSolvesEveryLevelInItsPar() throws {
        for (i, level) in Puzzle.levels.enumerated() {
            var state = engine.startPuzzle(level, index: i)
            for _ in 0..<level.par {
                state = engine.commit(state, fold: try XCTUnwrap(PuzzleSolver.nextFold(state), "hoja \(level.number)"))
            }
            XCTAssertEqual(state.phase, .finished, "hoja \(level.number)")
            XCTAssertEqual(state.puzzle?.stars, 3, "hoja \(level.number)")
        }
    }

    func testNoHintWhenTheSheetIsSolvedOrIsNotAPuzzle() {
        let start = engine.startPuzzle(Puzzle.levels[0], index: 0)
        let solved = engine.commit(start, fold: Fold(grab: start.dots[0].pos, to: start.holes[0].pos))
        XCTAssertNil(PuzzleSolver.nextFold(solved))
        XCTAssertNil(PuzzleSolver.nextFold(engine.start(seed: 1, aspect: 1.5)))
    }

    /// Sin huecos libres no hay doblez que proponer.
    func testNoHintWhenThereIsNoWayOut() {
        var state = engine.startPuzzle(Puzzle.levels[0], index: 0)
        state.holes = []
        XCTAssertNil(PuzzleSolver.nextFold(state))
    }
}
