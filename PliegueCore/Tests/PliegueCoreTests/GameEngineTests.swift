import XCTest
@testable import PliegueCore

final class GameEngineTests: XCTestCase {
    private let engine = GameEngine()
    private let aspect: Float = 1.6
    private let vertical = Fold(grab: Vec2(0, 0.8), to: Vec2(0.8, 0.8)) // pliegue en x = 0,4

    /// Estado con puntos y huecos a medida, más un punto extra que no se mueve para que no se regenere la hoja.
    private func customState(dots: [InkDot], holes: [Hole], stains: [Stain] = [], streak: Int = 0) -> GameState {
        var s = engine.start(seed: 1, aspect: aspect)
        s.dots = dots + [InkDot(id: 99, pos: Vec2(0.8, 1.4))]
        s.holes = holes + [Hole(id: 98, pos: Vec2(0.8, 0.2), radius: 0.09)]
        s.stains = stains
        s.streak = streak
        return s
    }

    func testReadyDoesNotRunTheClock() {
        let s = engine.start(seed: 3, aspect: aspect)
        XCTAssertEqual(s.phase, .ready)
        XCTAssertEqual(engine.tick(s, dtMs: 5_000).elapsedMs, 0)
    }

    func testFirstFoldStartsTheClockAndScores() {
        let s = customState(
            dots: [InkDot(id: 1, pos: Vec2(0.2, 0.5)), InkDot(id: 2, pos: Vec2(0.1, 1.0))],
            holes: [Hole(id: 3, pos: Vec2(0.6, 0.5), radius: 0.09), Hole(id: 4, pos: Vec2(0.7, 1.0), radius: 0.09)]
        )
        let after = engine.commit(s, fold: vertical)
        XCTAssertEqual(after.phase, .playing)
        XCTAssertEqual(after.score, 400 + 2 * Scoring.perfectBonus)
        XCTAssertEqual(after.streak, 1)
        XCTAssertEqual(after.dots.map(\.id), [99])
    }

    func testStainBreaksTheStreakButMatchesStillCount() {
        let s = customState(
            dots: [InkDot(id: 1, pos: Vec2(0.2, 0.5)), InkDot(id: 2, pos: Vec2(0.1, 1.2))],
            holes: [Hole(id: 3, pos: Vec2(0.6, 0.5), radius: 0.09), Hole(id: 4, pos: Vec2(0.9, 0.2), radius: 0.09)],
            stains: [Stain(id: 5, pos: Vec2(0.7, 1.2), radius: 0.075)],
            streak: 1
        )
        let after = engine.commit(s, fold: vertical)
        XCTAssertEqual(after.score, Scoring.foldPoints(matched: 1, perfects: 1, streak: 1))
        XCTAssertEqual(after.streak, 0)
        XCTAssertEqual(after.lastOutcome?.stained, true)
    }

    func testMatchEndsAfterItsDuration() {
        var s = engine.start(seed: 5, aspect: aspect)
        s.phase = .playing
        for _ in 0..<44 { s = engine.tick(s, dtMs: 1_000) }
        XCTAssertEqual(s.phase, .playing)
        s = engine.tick(s, dtMs: 1_000)
        XCTAssertEqual(s.phase, .finished)
    }

    func testGrabOnlyNearTheEdge() {
        let s = engine.start(seed: 7, aspect: aspect)
        XCTAssertNil(engine.beginDrag(s, at: Vec2(0.5, 0.8)))
        XCTAssertNotNil(engine.beginDrag(s, at: Vec2(0.03, 0.8)))
        XCTAssertNotNil(engine.beginDrag(s, at: Vec2(-0.03, 0.8)))
    }

    func testShortDragIsCancelled() throws {
        let s = engine.start(seed: 7, aspect: aspect)
        let dragging = engine.updateDrag(try XCTUnwrap(engine.beginDrag(s, at: Vec2(0, 0.8))), to: Vec2(0.02, 0.8))
        let after = engine.endDrag(dragging)
        XCTAssertNil(after.drag)
        XCTAssertEqual(after.foldCount, 0)
    }

    func testDailyRulesRotateAndStaySolvable() {
        for day in 20_000..<20_100 {
            XCTAssertNotEqual(Daily.rule(forEpochDay: day).name, Daily.rule(forEpochDay: day + 1).name)
        }
        for rule in Daily.rules {
            let config = rule.apply(GameConfig())
            let generator = SheetGenerator(config: config)
            for seed in Int64(0)..<100 {
                var random = SeededRandom(seed: seed)
                for stage in config.stages {
                    let layout = generator.generate(stage: stage, aspect: Daily.aspect, random: &random, firstId: 1)
                    let res = FoldResolver.resolve(dots: layout.dots, holes: layout.holes, stains: layout.stains,
                                                   fold: layout.seedFold, perfectRatio: config.perfectRatio)
                    XCTAssertEqual(res.matches.count, layout.dots.count, "\(rule.name), semilla \(seed)")
                }
            }
        }
    }
}
