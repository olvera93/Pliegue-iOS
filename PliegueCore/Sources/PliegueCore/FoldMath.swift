import Foundation

/// Geometría del doblez. El pliegue es la mediatriz entre el punto agarrado A y el dedo B.
/// Con M el punto medio y n el vector unitario de A hacia B, un punto P está en la solapa
/// si (P − M) · n < 0, y su reflejo es P' = P − 2 ((P − M) · n) n.
public enum FoldMath {

    public static func mid(_ f: Fold) -> Vec2 { (f.grab + f.to) * 0.5 }

    public static func normal(_ f: Fold) -> Vec2 {
        let d = f.to - f.grab
        let len = d.length
        return len < 1e-6 ? Vec2(1, 0) : d * (1 / len)
    }

    public static func length(_ f: Fold) -> Float { f.grab.distance(to: f.to) }

    /// Distancia con signo al pliegue: negativa en el lado de la solapa.
    public static func side(_ p: Vec2, _ f: Fold) -> Float { (p - mid(f)).dot(normal(f)) }

    public static func isOnFlap(_ p: Vec2, _ f: Fold) -> Bool { side(p, f) < 0 }

    public static func reflect(_ p: Vec2, _ f: Fold) -> Vec2 { p - normal(f) * (2 * side(p, f)) }

    /// Posición durante la animación: t = 0 en su sitio, t = 1 reflejado. Entre medias la solapa
    /// se aplasta contra el pliegue y se da la vuelta, un 3D falso muy barato.
    public static func foldedPosition(_ p: Vec2, _ f: Fold, _ t: Float) -> Vec2 {
        let k = 1 - cos(Float.pi * t)
        return p - normal(f) * (k * side(p, f))
    }

    public static func sheet(_ aspect: Float) -> [Vec2] {
        [Vec2(0, 0), Vec2(1, 0), Vec2(1, aspect), Vec2(0, aspect)]
    }

    public static func isInsideSheet(_ p: Vec2, _ aspect: Float, margin: Float = 0) -> Bool {
        p.x >= margin && p.x <= 1 - margin && p.y >= margin && p.y <= aspect - margin
    }

    public static func distanceToEdge(_ p: Vec2, _ aspect: Float) -> Float {
        min(min(p.x, 1 - p.x), min(p.y, aspect - p.y))
    }

    public static func clampToSheet(_ p: Vec2, _ aspect: Float) -> Vec2 {
        Vec2(min(max(p.x, 0), 1), min(max(p.y, 0), aspect))
    }

    /// Recorta un polígono convexo por el pliegue. keepFlap = true conserva el lado de la solapa.
    public static func clipPolygon(_ poly: [Vec2], _ f: Fold, keepFlap: Bool) -> [Vec2] {
        var out: [Vec2] = []
        let sign: Float = keepFlap ? -1 : 1
        for i in poly.indices {
            let cur = poly[i]
            let nxt = poly[(i + 1) % poly.count]
            let sc = side(cur, f) * sign
            let sn = side(nxt, f) * sign
            let curIn = sc >= 0
            let nxtIn = sn >= 0
            if curIn { out.append(cur) }
            if curIn != nxtIn { out.append(lerp(cur, nxt, sc / (sc - sn))) }
        }
        return out
    }

    /// Segmento del pliegue dentro de la hoja, o nil si no la cruza.
    public static func creaseSegment(_ f: Fold, _ aspect: Float) -> Crease? {
        let m = mid(f)
        let n = normal(f)
        let dir = Vec2(-n.y, n.x)
        let corners = sheet(aspect)
        var tMin = Float.infinity
        var tMax = -Float.infinity
        for i in corners.indices {
            let p = corners[i]
            let e = corners[(i + 1) % corners.count] - p
            let den = dir.x * e.y - dir.y * e.x
            if abs(den) < 1e-9 { continue }
            let w = p - m
            let s = (w.x * e.y - w.y * e.x) / den
            let u = (w.x * dir.y - w.y * dir.x) / den
            if u >= -1e-5 && u <= 1 + 1e-5 {
                tMin = min(tMin, s)
                tMax = max(tMax, s)
            }
        }
        if tMin == .infinity || tMax - tMin < 1e-4 { return nil }
        return Crease(a: m + dir * tMin, b: m + dir * tMax)
    }

    /// Parte de un segmento en un lado del pliegue, o nil si no queda nada.
    public static func clipSegment(_ c: Crease, _ f: Fold, keepFlap: Bool) -> Crease? {
        let sign: Float = keepFlap ? -1 : 1
        let sa = side(c.a, f) * sign
        let sb = side(c.b, f) * sign
        if sa < 0 && sb < 0 { return nil }
        if sa >= 0 && sb >= 0 { return c }
        let m = lerp(c.a, c.b, sa / (sa - sb))
        return sa >= 0 ? Crease(a: c.a, b: m) : Crease(a: m, b: c.b)
    }
}
