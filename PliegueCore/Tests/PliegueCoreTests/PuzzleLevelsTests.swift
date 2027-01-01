import XCTest
@testable import PliegueCore

final class PuzzleLevelsTests: XCTestCase {
    private let engine = GameEngine()
    /// Las hojas de los capítulos y una muestra de Sin fin, con todos sus tipos y dificultades.
    private static let sheets = Puzzle.levels + (1...60).map(Endless.level)

    /// Mínimo de dobleces para resolver una hoja. Un doblez útil siempre lleva un punto exactamente a
    /// un hueco, así que basta probar el pliegue de cada pareja (punto, hueco) que queda.
    private func minimumFolds(_ start: GameState, limit: Int = 6) -> Int? {
        var frontier = [start]
        var seen = Set<[Int]>()
        for depth in 1...limit {
            var next: [GameState] = []
            for s in frontier {
                for d in s.dots {
                    for h in s.holes {
                        let after = engine.commit(s, fold: Fold(grab: d.pos, to: h.pos))
                        guard let outcome = after.lastOutcome, !outcome.stained, !outcome.matches.isEmpty else { continue }
                        if after.phase == .finished { return depth }
                        let key = after.dots.map(\.id).sorted() + [-1] + after.holes.map(\.id).sorted()
                        if seen.insert(key).inserted { next.append(after) }
                    }
                }
            }
            frontier = next
        }
        return nil
    }

    func testEveryLevelIsSolvableInExactlyItsPar() {
        for (i, level) in Self.sheets.enumerated() {
            XCTAssertEqual(minimumFolds(engine.startPuzzle(level, index: i)), level.par, "\(level.number) \(level.title)")
        }
    }

    func testChaptersCoverEveryLevelInOrder() {
        XCTAssertEqual(Puzzle.chapters.flatMap { Array($0.range) }, Array(Puzzle.levels.indices))
        XCTAssertEqual(Puzzle.levels.map(\.number), Array(1...Puzzle.levels.count))
        XCTAssertTrue(Puzzle.endsChapter(11))
        XCTAssertFalse(Puzzle.endsChapter(12))
        XCTAssertTrue(Puzzle.endsChapter(23))
        XCTAssertTrue(Puzzle.endsChapter(35))
        XCTAssertTrue(Puzzle.endsChapter(47))
    }

    /// Margen con el borde y separación entre marcas, para que ninguna hoja quede ilegible.
    func testEveryLevelIsWellFormed() {
        for level in Self.sheets {
            XCTAssertEqual(level.dots.count, level.holes.count, "\(level.number) \(level.title)")
            let points = level.dots + level.holes
            for (i, a) in points.enumerated() {
                XCTAssertTrue((0.085...0.915).contains(a.x) && (0.085...1.415).contains(a.y), "\(level.number) \(level.title)")
                for b in points[(i + 1)...] {
                    let dx = a.x - b.x, dy = a.y - b.y
                    XCTAssertGreaterThan((dx * dx + dy * dy).squareRoot(), 0.19, "\(level.number) \(level.title)")
                }
            }
        }
    }

    /// Los huecos con vaivén no salen de la hoja ni tocan puntos, manchas u otros huecos.
    func testMovingHolesKeepClearOfEverything() {
        for (i, level) in Self.sheets.enumerated() where !level.motions.isEmpty {
            var state = engine.startPuzzle(level, index: i)
            for _ in 0..<60 {
                state = engine.tick(state, dtMs: 100)
                for hole in state.holes where hole.sway != nil {
                    let name = "\(level.number) \(level.title)"
                    XCTAssertTrue((0.085...0.915).contains(hole.pos.x) && (0.085...1.415).contains(hole.pos.y), name)
                    for other in state.holes where other.id != hole.id {
                        XCTAssertGreaterThan(hole.pos.distance(to: other.pos), hole.radius + other.radius - 0.005, name)
                    }
                    for dot in state.dots { XCTAssertGreaterThan(hole.pos.distance(to: dot.pos), hole.radius + 0.035, name) }
                    for stain in state.stains { XCTAssertGreaterThan(hole.pos.distance(to: stain.pos), hole.radius + stain.radius - 0.005, name) }
                }
            }
        }
    }

    /// El vaivén vuelve a su sitio cada período y un doblez fuera de tiempo no encaja.
    func testMovingHoleNeedsTheRightMoment() throws {
        let index = try XCTUnwrap(Puzzle.levels.firstIndex { !$0.motions.isEmpty })
        let start = engine.startPuzzle(Puzzle.levels[index], index: index)
        let hole = try XCTUnwrap(start.holes.first { $0.sway != nil })
        let period = engine.config.swayPeriodMs
        let far = try XCTUnwrap(engine.tick(start, dtMs: period / 4).holes.first { $0.id == hole.id })
        XCTAssertGreaterThan(far.pos.distance(to: hole.pos), hole.radius * 2)
        let back = try XCTUnwrap(engine.tick(start, dtMs: period).holes.first { $0.id == hole.id })
        XCTAssertLessThan(back.pos.distance(to: hole.pos), 0.001)
    }

    func testStainRejectsTheFoldAndItDoesNotCount() throws {
        let index = try XCTUnwrap(Puzzle.levels.firstIndex { !$0.stains.isEmpty })
        let start = engine.startPuzzle(Puzzle.levels[index], index: index)
        var rejected: GameState?
        for d in start.dots {
            for h in start.holes {
                let after = engine.commit(start, fold: Fold(grab: d.pos, to: h.pos))
                if after.lastOutcome?.stained == true { rejected = after }
            }
        }
        let r = try XCTUnwrap(rejected)
        XCTAssertEqual(r.dots, start.dots)
        XCTAssertEqual(r.puzzle?.moves, 0)
    }

    func testSolvingGivesStarsAndPuzzleHasNoClock() {
        let start = engine.startPuzzle(Puzzle.levels[0], index: 0)
        XCTAssertEqual(engine.tick(start, dtMs: 60_000), start)
        let solved = engine.commit(start, fold: Fold(grab: start.dots[0].pos, to: start.holes[0].pos))
        XCTAssertEqual(solved.phase, .finished)
        XCTAssertEqual(solved.puzzle?.stars, 3)
    }
}
