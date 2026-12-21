import XCTest
@testable import PliegueCore

final class SheetGeneratorTests: XCTestCase {
    func testEveryLayoutIsSolvedByItsSeedFold() {
        let config = GameConfig()
        let generator = SheetGenerator(config: config)
        for seed in Int64(0)..<500 {
            var random = SeededRandom(seed: seed)
            for stage in config.stages {
                let aspect = 1.3 + random.nextFloat() * 0.6
                let layout = generator.generate(stage: stage, aspect: aspect, random: &random, firstId: 1)
                XCTAssertFalse(layout.dots.isEmpty)
                XCTAssertEqual(layout.dots.count, layout.holes.count)
                for p in layout.dots.map(\.pos) + layout.holes.map(\.pos) {
                    XCTAssertTrue(FoldMath.isInsideSheet(p, aspect, margin: config.margin - 1e-4), "fuera: \(p), semilla \(seed)")
                }
                let res = FoldResolver.resolve(dots: layout.dots, holes: layout.holes, stains: layout.stains,
                                               fold: layout.seedFold, perfectRatio: config.perfectRatio)
                XCTAssertEqual(res.matches.count, layout.dots.count, "semilla \(seed)")
                XCTAssertFalse(res.stained)
            }
        }
    }

    func testSameSeedSameSheet() {
        let a = GameEngine().start(seed: 20261220, aspect: Daily.aspect, daily: true)
        let b = GameEngine().start(seed: 20261220, aspect: Daily.aspect, daily: true)
        XCTAssertEqual(a.dots, b.dots)
        XCTAssertEqual(a.holes, b.holes)
    }
}
