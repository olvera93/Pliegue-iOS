import XCTest
@testable import PliegueCore

final class FoldMathTests: XCTestCase {
    private let aspect: Float = 1.6
    // Agarra el borde izquierdo y lo lleva a x = 0,8: el pliegue es la vertical x = 0,4.
    private let vertical = Fold(grab: Vec2(0, 0.8), to: Vec2(0.8, 0.8))

    func testReflectAcrossVerticalCrease() {
        let r = FoldMath.reflect(Vec2(0.2, 0.3), vertical)
        XCTAssertEqual(r.x, 0.6, accuracy: 1e-4)
        XCTAssertEqual(r.y, 0.3, accuracy: 1e-4)
    }

    func testFlapIsTheGrabbedSide() {
        XCTAssertTrue(FoldMath.isOnFlap(Vec2(0.1, 1.2), vertical))
        XCTAssertFalse(FoldMath.isOnFlap(Vec2(0.7, 1.2), vertical))
    }

    func testGrabLandsOnFinger() {
        let f = Fold(grab: Vec2(1, 1.4), to: Vec2(0.55, 0.9))
        let r = FoldMath.reflect(f.grab, f)
        XCTAssertEqual(r.x, f.to.x, accuracy: 1e-4)
        XCTAssertEqual(r.y, f.to.y, accuracy: 1e-4)
    }

    func testFoldedPositionGoesFromOriginalToReflection() {
        let p = Vec2(0.15, 0.5)
        XCTAssertEqual(FoldMath.foldedPosition(p, vertical, 0).x, p.x, accuracy: 1e-4)
        XCTAssertEqual(FoldMath.foldedPosition(p, vertical, 1).x, FoldMath.reflect(p, vertical).x, accuracy: 1e-4)
    }

    func testClippedPartsAddUpToTheSheet() {
        let f = Fold(grab: Vec2(0.3, 0), to: Vec2(0.6, 0.9))
        let sheet = FoldMath.sheet(aspect)
        let flap = FoldMath.clipPolygon(sheet, f, keepFlap: true)
        let fixed = FoldMath.clipPolygon(sheet, f, keepFlap: false)
        XCTAssertEqual(area(sheet), area(flap) + area(fixed), accuracy: 1e-3)
        XCTAssertGreaterThan(area(flap), 0)
    }

    func testCreaseCrossesTheWholeSheet() throws {
        let c = try XCTUnwrap(FoldMath.creaseSegment(vertical, aspect))
        XCTAssertEqual(c.a.x, 0.4, accuracy: 1e-4)
        XCTAssertEqual(c.b.x, 0.4, accuracy: 1e-4)
        XCTAssertEqual(abs(c.a.y - c.b.y), aspect, accuracy: 1e-4)
    }

    private func area(_ poly: [Vec2]) -> Float {
        var s: Float = 0
        for i in poly.indices {
            let a = poly[i]
            let b = poly[(i + 1) % poly.count]
            s += a.x * b.y - b.x * a.y
        }
        return abs(s) / 2
    }
}
