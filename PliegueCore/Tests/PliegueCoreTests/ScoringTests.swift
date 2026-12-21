import XCTest
@testable import PliegueCore

final class ScoringTests: XCTestCase {
    func testPointsGrowWithTheSquareOfDotsInOneFold() {
        XCTAssertEqual(Scoring.foldPoints(matched: 1, perfects: 0, streak: 0), 100)
        XCTAssertEqual(Scoring.foldPoints(matched: 2, perfects: 0, streak: 0), 400)
        XCTAssertEqual(Scoring.foldPoints(matched: 3, perfects: 0, streak: 0), 900)
    }

    func testStreakMultipliesAndPerfectsAddOnTop() {
        XCTAssertEqual(Scoring.foldPoints(matched: 2, perfects: 0, streak: 1), 480)
        XCTAssertEqual(Scoring.foldPoints(matched: 3, perfects: 2, streak: 2), 1450)
        XCTAssertEqual(Scoring.streakMultiplier(7), 2)
    }

    func testMedals() {
        XCTAssertNil(Medal.forScore(1_499))
        XCTAssertEqual(Medal.forScore(1_500), .bronze)
        XCTAssertEqual(Medal.forScore(3_100), .silver)
        XCTAssertEqual(Medal.forScore(9_000), .gold)
    }
}
