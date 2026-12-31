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

    /// La pista se sigue con el dedo: se agarra del borde y, aunque el toque y el destino se desvíen
    /// casi 20 puntos de pantalla, el doblez encaja lo mismo que la solución.
    func testFollowingTheHintGestureSolvesEveryLevelInItsPar() throws {
        let offs = [Vec2(0, 0), Vec2(0.05, 0), Vec2(-0.05, 0), Vec2(0, 0.05), Vec2(0, -0.05)]
        for (i, level) in Puzzle.levels.enumerated() {
            var state = engine.startPuzzle(level, index: i)
            for _ in 0..<level.par {
                let hint = try XCTUnwrap(PuzzleSolver.hint(state), "hoja \(level.number)")
                let target = hint.gesture.to
                XCTAssertLessThan(target.distance(to: FoldMath.clampToSheet(target, state.aspect)), 0.02, "hoja \(level.number)")
                XCTAssertGreaterThan(FoldMath.length(hint.gesture), 0.2, "hoja \(level.number)")
                for off in offs {
                    let start = hint.guidedGrab(hint.gesture.grab + off)
                    var drag = try XCTUnwrap(engine.beginDrag(state, at: start), "hoja \(level.number)")
                    drag.drag = hint.guided(Fold(grab: start, to: target + off))
                    XCTAssertTrue(hint.isReady(engine.preview(drag)), "hoja \(level.number), desvío \(off)")
                }
                var drag = try XCTUnwrap(engine.beginDrag(state, at: hint.gesture.grab))
                drag.drag = hint.gesture
                state = engine.endDrag(drag)
            }
            XCTAssertEqual(state.phase, .finished, "hoja \(level.number)")
            XCTAssertEqual(state.puzzle?.stars, 3, "hoja \(level.number)")
        }
    }

    /// Lejos de las marcas, el jugador dobla por donde quiera.
    func testHintLeavesOtherFoldsAlone() throws {
        let hint = try XCTUnwrap(PuzzleSolver.hint(engine.startPuzzle(Puzzle.levels[0], index: 0)))
        let other = Fold(grab: Vec2(0.5, 0), to: Vec2(0.5, 0.4))
        XCTAssertEqual(hint.guided(other), other)
        XCTAssertEqual(hint.guidedGrab(other.grab), other.grab)
        XCTAssertFalse(hint.isReady(nil))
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
