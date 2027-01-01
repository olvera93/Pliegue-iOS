import Foundation

/// Punto o vector en unidades de hoja: el ancho de la hoja vale 1 y el alto, su proporción.
public struct Vec2: Equatable, Hashable, Sendable {
    public var x: Float
    public var y: Float

    public init(_ x: Float, _ y: Float) {
        self.x = x
        self.y = y
    }

    public static let zero = Vec2(0, 0)

    public static func + (a: Vec2, b: Vec2) -> Vec2 { Vec2(a.x + b.x, a.y + b.y) }
    public static func - (a: Vec2, b: Vec2) -> Vec2 { Vec2(a.x - b.x, a.y - b.y) }
    public static func * (a: Vec2, s: Float) -> Vec2 { Vec2(a.x * s, a.y * s) }

    public func dot(_ o: Vec2) -> Float { x * o.x + y * o.y }
    public var length: Float { (x * x + y * y).squareRoot() }
    public func distance(to o: Vec2) -> Float { (self - o).length }
}

public func lerp(_ a: Vec2, _ b: Vec2, _ t: Float) -> Vec2 {
    Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t)
}
