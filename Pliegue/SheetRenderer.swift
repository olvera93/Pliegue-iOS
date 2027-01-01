import PliegueCore
import SwiftUI

/// Dónde está la hoja en pantalla: esquina superior izquierda y puntos por unidad de hoja.
struct SheetRect {
    let left: CGFloat
    let top: CGFloat
    let scale: CGFloat

    func px(_ v: Vec2) -> CGPoint { CGPoint(x: left + CGFloat(v.x) * scale, y: top + CGFloat(v.y) * scale) }
    func units(_ p: CGPoint) -> Vec2 { Vec2(Float((p.x - left) / scale), Float((p.y - top) / scale)) }

    /// La hoja más grande con esa proporción que cabe centrada en el área.
    static func fit(_ size: CGSize, aspect: Float) -> SheetRect {
        let a = CGFloat(aspect)
        let w = min(size.width, size.height / a)
        return SheetRect(left: (size.width - w) / 2, top: (size.height - w * a) / 2, scale: w)
    }
}

/// Valores de animación que calcula la vista a partir del reloj y que el dibujo solo lee.
struct SheetVisuals {
    /// Cuánto sigue doblada la solapa del último doblez confirmado (1 → 0 al desplegarse).
    var foldK: Float
    /// Progreso del efecto de encaje (0 → 1).
    var burst: Float
    /// Aparición de la disposición actual (0 → 1).
    var appear: Float
    /// Dedo fantasma del tutorial, en unidades de hoja, y su opacidad.
    var ghost: Vec2?
    var ghostAlpha: Float
    /// Gesto que propone la pista, si hay una a la vista: del borde (1) al destino (2).
    var hint: Fold?
    /// Verdadero mientras el jugador dobla: ya no hace falta enseñarle dónde agarrar.
    var hintDragging = false
}

enum SheetRenderer {

    static func draw(
        _ ctx: GraphicsContext,
        state s: GameState,
        preview: FoldResolution?,
        visuals v: SheetVisuals,
        palette: Palette,
        rect r: SheetRect,
        config: GameConfig
    ) {
        let p = s.isGlass ? palette.onGlass : palette
        // Al terminar una hoja de vidrio, las marcas se desvanecen y queda solo el vitral.
        let marks = s.isGlass && s.phase == .finished ? 1 - easeOut(Double(v.burst)) : 1
        let sheet = FoldMath.sheet(s.aspect)
        let fold: Fold?
        let k: Float
        if let drag = s.drag, FoldMath.length(drag) >= config.minDrag {
            fold = drag
            k = 1
        } else if let outcome = s.lastOutcome, v.foldK > 0.001 {
            fold = outcome.fold
            k = v.foldK
        } else {
            fold = nil
            k = 0
        }
        let creaseWidth: CGFloat = 1.5

        // 1. Parte fija de la hoja y sus marcas de pliegue.
        if let fold {
            let fixed = FoldMath.clipPolygon(sheet, fold, keepFlap: false)
            ctx.fill(polygon(fixed, r), with: .color(p.paper))
            if s.isGlass { drawGlass(ctx, s, v, p.glass, r, outline: fixed, clip: { FoldMath.clipPolygon($0, fold, keepFlap: false) }) }
            for c in s.creases {
                if let seg = FoldMath.clipSegment(c, fold, keepFlap: false) {
                    ctx.stroke(line(r.px(seg.a), r.px(seg.b)), with: .color(p.crease.opacity(marks)), lineWidth: creaseWidth)
                }
            }
        } else {
            ctx.fill(polygon(sheet, r), with: .color(p.paper))
            if s.isGlass { drawGlass(ctx, s, v, p.glass, r, outline: sheet) }
            for c in s.creases {
                ctx.stroke(line(r.px(c.a), r.px(c.b)), with: .color(p.crease.opacity(marks)), lineWidth: creaseWidth)
            }
        }

        // 2. Puntos que no se mueven.
        let appear = CGFloat(v.appear)
        let dotRadius = CGFloat(config.dotRadius) * r.scale * (0.5 + 0.5 * appear)
        for d in s.dots {
            if let fold, FoldMath.isOnFlap(d.pos, fold) { continue }
            drawDot(ctx, d, r.px(d.pos), dotRadius, p, appear)
        }

        // 3. La solapa doblada, con sombra y las marcas que lleva encima.
        if let fold, k > 0.001 {
            let flapPoly = FoldMath.clipPolygon(sheet, fold, keepFlap: true)
            if flapPoly.count >= 3 {
                let moved = polygon(flapPoly.map { FoldMath.foldedPosition($0, fold, k) }, r)
                let lift = CGFloat(sin(Double.pi * Double(k)))
                let shadow = Color.black.opacity(0.09 * Double(min(1, k * 2)))
                for (dx, dy) in [(3 + 6 * lift, 5 + 10 * lift), (1.5 + 3 * lift, 2.5 + 5 * lift)] {
                    var shadowCtx = ctx
                    shadowCtx.translateBy(x: dx, y: dy)
                    shadowCtx.fill(moved, with: .color(shadow))
                }
                ctx.fill(moved, with: .color(k > 0.5 ? p.flap : p.paper))
                if s.isGlass {
                    drawGlass(ctx, s, v, p.glass, r, outline: flapPoly,
                              clip: { FoldMath.clipPolygon($0, fold, keepFlap: true) },
                              move: { FoldMath.foldedPosition($0, fold, k) })
                }
                for c in s.creases {
                    if let seg = FoldMath.clipSegment(c, fold, keepFlap: true) {
                        let a = r.px(FoldMath.foldedPosition(seg.a, fold, k))
                        let b = r.px(FoldMath.foldedPosition(seg.b, fold, k))
                        ctx.stroke(line(a, b), with: .color(p.crease.opacity(marks)), lineWidth: creaseWidth)
                    }
                }
                if let edge = FoldMath.creaseSegment(fold, s.aspect) {
                    ctx.stroke(line(r.px(edge.a), r.px(edge.b)), with: .color(p.creaseFold),
                               style: StrokeStyle(lineWidth: 2, lineCap: .round))
                }
            }
        }

        // Recorrido de los huecos que se mueven; con una pista a la vista, también su sitio.
        for h in s.holes {
            guard let sway = h.sway else { continue }
            ctx.stroke(line(r.px(sway.home - sway.by), r.px(sway.home + sway.by)), with: .color(p.quiet.opacity(0.35 * appear)),
                       style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [2, 6]))
            if v.hint != nil {
                ctx.stroke(circle(r.px(sway.home), CGFloat(h.radius) * r.scale), with: .color(p.accent.opacity(0.6)),
                           style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            }
        }

        // 4. Huecos: se iluminan si la vista previa mete un punto en ellos.
        let glowing = Set(preview?.matches.map(\.hole.id) ?? [])
        for h in s.holes {
            let c = r.px(h.pos)
            let radius = CGFloat(h.radius) * r.scale * (0.6 + 0.4 * appear)
            let glow = glowing.contains(h.id)
            let dimmed: CGFloat = (fold != nil && k > 0.5 && FoldMath.isOnFlap(h.pos, fold!)) ? 0.3 : 1
            let alpha = appear * dimmed
            if let color = h.color {
                let ink = p.glass.inks[color]
                ctx.fill(circle(c, radius), with: .color(ink.opacity((glow ? 0.4 : 0.15) * alpha)))
                ctx.stroke(circle(c, radius), with: .color(ink.opacity(alpha)), lineWidth: glow ? 4 : 2.2)
                ctx.fill(symbol(color, c, 6), with: .color(ink.opacity(alpha)))
            } else {
                let color = glow ? p.accent : p.ink
                ctx.fill(circle(c, radius), with: .color(color.opacity(0.08 * alpha)))
                ctx.stroke(circle(c, radius), with: .color(color.opacity((glow ? 0.95 : 0.5) * alpha)), lineWidth: glow ? 2.5 : 1.8)
            }
        }

        // 5. Manchas, siempre visibles; en rojo si el doblez en curso llevaría un punto a una.
        let warn = preview?.stained == true
        for st in s.stains { drawStain(ctx, st, p, r, appear * CGFloat(marks), warn) }

        // 6. Puntos que viajan en la solapa.
        if let fold, k > 0.001 {
            for d in s.dots where FoldMath.isOnFlap(d.pos, fold) {
                drawDot(ctx, d, r.px(FoldMath.foldedPosition(d.pos, fold, k)), dotRadius, p, appear)
            }
        }

        // 7. Encajes: el hueco se llena de color, lanza un anillo y desaparece.
        if s.lastOutcome != nil && v.burst < 1 {
            drawBurst(ctx, s, v, p, r)
        }

        // 8. Pista: la línea del pliegue y el camino del dedo, del 1 al 2.
        if let hint = v.hint {
            if let edge = FoldMath.creaseSegment(hint, s.aspect) {
                ctx.stroke(line(r.px(edge.a), r.px(edge.b)), with: .color(p.accent.opacity(0.55)),
                           style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [7, 7]))
            }
            drawHintPath(ctx, hint, v, p, r)
        }

        // 9. Dedo fantasma del tutorial.
        if let ghost = v.ghost, v.ghostAlpha > 0 {
            let c = r.px(ghost)
            let a = Double(v.ghostAlpha)
            ctx.fill(circle(c, 22), with: .color(p.ink.opacity(0.12 * a)))
            ctx.stroke(circle(c, 22), with: .color(p.ink.opacity(0.45 * a)), lineWidth: 1.5)
        }
    }

    /// El vidrio de una parte de la hoja: los trozos pintados, el plomo entre ellos y el brillo.
    /// Los del último doblez se extienden desde su hueco. `clip` recorta cada trozo a esa parte y
    /// `move` lo lleva con la solapa.
    private static func drawGlass(
        _ ctx: GraphicsContext, _ s: GameState, _ v: SheetVisuals, _ g: GlassColors, _ r: SheetRect,
        outline: [Vec2],
        clip: ([Vec2]) -> [Vec2] = { $0 },
        move: (Vec2) -> Vec2 = { $0 }
    ) {
        guard outline.count >= 3 else { return }
        let sheet = polygon(outline.map(move), r)
        let spread = easeOut(Double(v.burst))
        let fresh = s.panes.count - (s.lastOutcome?.matches.count ?? 0)
        // Durante el juego el color es suave; al llenar el último hueco, el vitral se enciende.
        let light = s.phase == .finished ? 0.6 + 0.35 * spread : 0.6
        var inner = ctx
        inner.clip(to: sheet)
        for (i, pane) in s.panes.enumerated() {
            let shape = clip(pane.shape)
            guard shape.count >= 3 else { continue }
            let path = polygon(shape.map(move), r)
            let grow = i >= fresh ? spread : 1
            var paint = inner
            paint.clip(to: path)
            if grow < 1 {
                paint.fill(circle(r.px(move(pane.center)), 1.9 * r.scale * CGFloat(grow)), with: .color(g.panes[pane.color].opacity(light)))
            } else {
                paint.fill(path, with: .color(g.panes[pane.color].opacity(light)))
            }
            inner.stroke(path, with: .color(g.lead.opacity(grow)), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
        }
        for (x, width) in [(Float(0.18), Float(0.16)), (0.42, 0.05)] {
            let band = [Vec2(x + 0.75, 0), Vec2(x + width + 0.75, 0), Vec2(x + width - 0.75, s.aspect), Vec2(x - 0.75, s.aspect)]
            let shape = clip(band)
            if shape.count >= 3 { inner.fill(polygon(shape.map(move), r), with: .color(g.sheen)) }
        }
        ctx.stroke(sheet, with: .color(g.edge), lineWidth: 1.5)
    }

    private static func drawDot(_ ctx: GraphicsContext, _ d: InkDot, _ c: CGPoint, _ radius: CGFloat, _ p: Palette, _ appear: CGFloat) {
        guard let color = d.color else {
            ctx.fill(circle(c, radius), with: .color(p.ink.opacity(appear)))
            return
        }
        ctx.fill(circle(c, radius), with: .color(p.glass.inks[color].opacity(appear)))
        ctx.stroke(circle(c, radius), with: .color(p.glass.halo.opacity(appear)), lineWidth: 2)
        ctx.fill(symbol(color, c, 5), with: .color(p.glass.halo.opacity(appear)))
    }

    /// Una forma por color (círculo, triángulo y cuadrado), para quien no los distingue bien.
    private static func symbol(_ color: Int, _ c: CGPoint, _ r: CGFloat) -> Path {
        switch color {
        case 0: return circle(c, r * 0.8)
        case 1:
            var path = Path()
            path.addLines([CGPoint(x: c.x, y: c.y - r), CGPoint(x: c.x + r * 0.95, y: c.y + r * 0.7), CGPoint(x: c.x - r * 0.95, y: c.y + r * 0.7)])
            path.closeSubpath()
            return path
        default: return Path(CGRect(x: c.x - r * 0.75, y: c.y - r * 0.75, width: r * 1.5, height: r * 1.5))
        }
    }

    private static func drawHintPath(_ ctx: GraphicsContext, _ hint: Fold, _ v: SheetVisuals, _ p: Palette, _ r: SheetRect) {
        let mark: CGFloat = 15
        let a = r.px(hint.grab)
        let b = r.px(hint.to)
        // Zona donde soltar: la misma en la que la hoja se ajusta sola al doblez de la pista.
        let zone = circle(b, CGFloat(Hint.reach) * r.scale)
        ctx.fill(zone, with: .color(p.accent.opacity(0.14)))
        ctx.stroke(zone, with: .color(p.accent), lineWidth: 1.5)
        if !v.hintDragging {
            let n = FoldMath.normal(hint)
            let dir = CGPoint(x: CGFloat(n.x), y: CGFloat(n.y))
            let start = CGPoint(x: a.x + dir.x * mark, y: a.y + dir.y * mark)
            let tip = CGPoint(x: b.x - dir.x * (mark + 3), y: b.y - dir.y * (mark + 3))
            var arrow = line(start, tip)
            for side in [CGFloat(1), -1] {
                arrow.move(to: tip)
                arrow.addLine(to: CGPoint(x: tip.x - dir.x * 11 - dir.y * 8 * side, y: tip.y - dir.y * 11 + dir.x * 8 * side))
            }
            ctx.stroke(arrow, with: .color(p.accent), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            drawMark(ctx, "1", a, mark, p)
        }
        drawMark(ctx, "2", b, mark, p)
    }

    private static func drawMark(_ ctx: GraphicsContext, _ number: String, _ c: CGPoint, _ radius: CGFloat, _ p: Palette) {
        ctx.fill(circle(c, radius), with: .color(p.accent))
        ctx.draw(Text(verbatim: number).font(.text(17, .semibold)).foregroundColor(p.paper), at: c)
    }

    private static func drawStain(_ ctx: GraphicsContext, _ st: Stain, _ p: Palette, _ r: SheetRect, _ appear: CGFloat, _ warn: Bool) {
        let c = r.px(st.pos)
        let radius = CGFloat(st.radius) * r.scale
        if warn { ctx.fill(circle(c, radius + 6), with: .color(p.accent.opacity(0.18 * appear))) }
        ctx.fill(circle(c, radius), with: .color(p.stain.opacity(0.22 * appear)))
        var hatch = ctx
        hatch.clip(to: circle(c, radius))
        var lines = Path()
        var x = -2 * radius
        while x < 2 * radius {
            lines.move(to: CGPoint(x: c.x + x - radius, y: c.y - radius))
            lines.addLine(to: CGPoint(x: c.x + x + radius, y: c.y + radius))
            x += 7
        }
        hatch.stroke(lines, with: .color(p.stain.opacity(0.85 * appear)), lineWidth: 1.5)
        ctx.stroke(circle(c, radius), with: .color((warn ? p.accent : p.stain).opacity(0.9 * appear)), lineWidth: warn ? 2.5 : 1.5)
    }

    private static func drawBurst(_ ctx: GraphicsContext, _ s: GameState, _ v: SheetVisuals, _ p: Palette, _ r: SheetRect) {
        guard let outcome = s.lastOutcome else { return }
        let b = Double(v.burst)
        for m in outcome.matches {
            let c = r.px(m.hole.pos)
            let radius = CGFloat(m.hole.radius) * r.scale
            let fill = CGFloat(easeOut(b / 0.25))
            let shrink = CGFloat(clamp01((b - 0.45) / 0.55))
            let tint = m.hole.color.map { p.glass.inks[$0] } ?? p.accent
            ctx.fill(circle(c, radius * (0.45 + 0.55 * fill) * (1 - 0.9 * shrink)), with: .color(tint.opacity(1 - shrink)))
            ctx.stroke(circle(c, radius + 0.18 * r.scale * CGFloat(easeOut(b))), with: .color(tint.opacity(0.8 * (1 - b))), lineWidth: 2)
            if m.perfect {
                let pb = clamp01((b - 0.1) / 0.9)
                ctx.stroke(circle(c, radius + 0.3 * r.scale * CGFloat(easeOut(pb))), with: .color(tint.opacity(0.5 * (1 - pb))), lineWidth: 1.5)
            }
        }

        // Texto flotante con los puntos ganados.
        let textAlpha = clamp01(b * 6) * (1 - clamp01((b - 0.7) / 0.3))
        guard textAlpha > 0 else { return }
        let anchor: Vec2
        if outcome.matches.isEmpty {
            anchor = outcome.fold.to
        } else {
            let xs = outcome.matches.map(\.hole.pos.x)
            anchor = Vec2(xs.reduce(0, +) / Float(xs.count), (outcome.matches.map(\.hole.pos.y).min() ?? 0) - 0.14)
        }
        let rise = Float(0.08 * easeOut(b))
        let center = r.px(Vec2(min(max(anchor.x, 0.2), 0.8), max(anchor.y - rise, 0.12)))
        var t = ctx
        t.opacity = textAlpha

        if s.puzzle != nil {
            // En el Puzle no hay puntos: solo se avisa del doblez bloqueado.
            if outcome.stained {
                t.draw(Text("una mancha lo impide").font(.text(14, .medium)).foregroundColor(p.quiet), at: center)
            }
            return
        }
        if !outcome.matches.isEmpty {
            if outcome.perfects > 0 {
                t.draw(Text("PERFECTO").font(.text(13, .semibold)).tracking(3).foregroundColor(p.accent),
                       at: CGPoint(x: center.x, y: center.y - 28))
            }
            t.draw(Text(verbatim: "+" + formatScore(outcome.points)).font(.text(28, .semibold)).foregroundColor(p.accent), at: center)
            if outcome.multiplier > 1 {
                t.draw(Text("racha \(formatMultiplier(outcome.multiplier))").font(.text(14, .medium)).foregroundColor(p.quiet),
                       at: CGPoint(x: center.x, y: center.y + 26))
            }
        }
        if outcome.stained {
            t.draw(Text("racha rota").font(.text(14, .medium)).foregroundColor(p.quiet),
                   at: CGPoint(x: center.x, y: center.y + (outcome.matches.isEmpty ? 0 : 48)))
        }
    }

    private static func polygon(_ points: [Vec2], _ r: SheetRect) -> Path {
        var path = Path()
        guard points.count >= 3 else { return path }
        path.addLines(points.map(r.px))
        path.closeSubpath()
        return path
    }

    private static func circle(_ c: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - radius, y: c.y - radius, width: radius * 2, height: radius * 2))
    }

    private static func line(_ a: CGPoint, _ b: CGPoint) -> Path {
        var path = Path()
        path.move(to: a)
        path.addLine(to: b)
        return path
    }
}
