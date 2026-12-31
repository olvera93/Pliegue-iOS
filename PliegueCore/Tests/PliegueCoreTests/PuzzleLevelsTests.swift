import XCTest
@testable import PliegueCore

final class PuzzleLevelsTests: XCTestCase {
    private let engine = GameEngine()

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
        for (i, level) in Puzzle.levels.enumerated() {
            XCTAssertEqual(minimumFolds(engine.startPuzzle(level, index: i)), level.par, "hoja \(level.number)")
        }
    }

    func testChaptersCoverEveryLevelInOrder() {
        XCTAssertEqual(Puzzle.chapters.flatMap { Array($0.range) }, Array(Puzzle.levels.indices))
        XCTAssertEqual(Puzzle.levels.map(\.number), Array(1...Puzzle.levels.count))
        XCTAssertTrue(Puzzle.endsChapter(11))
        XCTAssertFalse(Puzzle.endsChapter(12))
        XCTAssertTrue(Puzzle.endsChapter(23))
        XCTAssertTrue(Puzzle.endsChapter(35))
    }

    /// Margen con el borde y separación entre marcas, para que ninguna hoja quede ilegible.
    func testEveryLevelIsWellFormed() {
        for level in Puzzle.levels {
            XCTAssertEqual(level.dots.count, level.holes.count, "hoja \(level.number)")
            let points = level.dots + level.holes
            for (i, a) in points.enumerated() {
                XCTAssertTrue((0.085...0.915).contains(a.x) && (0.085...1.415).contains(a.y), "hoja \(level.number)")
                for b in points[(i + 1)...] {
                    let dx = a.x - b.x, dy = a.y - b.y
                    XCTAssertGreaterThan((dx * dx + dy * dy).squareRoot(), 0.19, "hoja \(level.number)")
                }
            }
        }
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
