import XCTest
@testable import PliegueCore

final class EndlessTests: XCTestCase {
    /// El número del nivel es la semilla: todos los jugadores ven la misma hoja.
    func testTheSameNumberAlwaysGivesTheSameSheet() {
        for n in [1, 8, 57] {
            let (a, b) = (Endless.level(n), Endless.level(n))
            XCTAssertEqual(a.dots, b.dots)
            XCTAssertEqual(a.holes, b.holes)
            XCTAssertEqual(a.stains, b.stains)
        }
    }

    func testEverySheetIsDifferent() {
        let sheets = (1...60).map { Endless.level($0).dots }
        XCTAssertEqual(Set(sheets).count, sheets.count)
    }

    /// Empieza suave, sube durante 30 niveles y cada diez deja un respiro y una hoja grande.
    func testDifficultyGrowsInWaves() {
        XCTAssertEqual([1, 2, 10, 12, 20, 31, 32, 40, 41, 50].map { Endless.level($0).par }, [2, 2, 3, 3, 4, 3, 4, 5, 3, 5])
        XCTAssertEqual(Endless.level(4).motions.count, 1)
        XCTAssertEqual(Endless.level(18).motions.count, 2)
        XCTAssertEqual(Endless.level(17).stains.count, 2)
        XCTAssertLessThan(Endless.level(36).holeRadius, Puzzle.holeRadius)
    }
}
