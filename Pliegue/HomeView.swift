import PliegueCore
import SwiftUI

struct HomeView: View {
    let model: GameModel
    let onPlay: (_ daily: Bool) -> Void
    let onPuzzles: () -> Void
    let onEndless: () -> Void
    let onSettings: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        // En pantallas bajas, o con letra grande, el contenido se desplaza en vez de cortarse.
        GeometryReader { geo in
            ScrollView {
                content.frame(maxWidth: .infinity, minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        let store = model.store
        let today = Today.now()
        return VStack(spacing: 0) {
            Spacer()
            SheetIcon().frame(width: 112, height: 112)
            Text(verbatim: "pliegue").font(.display(72)).foregroundStyle(p.ink).padding(.top, 28)
            Text("Un doblez. Una decisión.").font(.text(17)).foregroundStyle(p.quiet)
            if store.bestScore > 0 {
                let medal = Medal.forScore(store.bestScore).map { " · " + loc($0.label) } ?? ""
                Text("Récord \(formatScore(store.bestScore))\(medal)")
                    .font(.text(15, .medium)).foregroundStyle(p.ink).padding(.top, 40)
            }
            VStack(spacing: 12) {
                PillButton(title: "Jugar", icon: "play.fill") { onPlay(false) }
                HStack(spacing: 12) {
                    PillButton(title: "Puzles", icon: "square.grid.3x3.fill", primary: false, action: onPuzzles)
                    PillButton(title: "Sin fin", icon: "infinity", primary: false, action: onEndless)
                }
                .frame(maxWidth: PillButton.maxWidth)
                PillButton(title: "Reto diario", icon: "calendar", primary: false) { onPlay(true) }
                Text("Hoy: \(loc(today.rule.name)) · \(loc(today.rule.description).lowercased())")
                    .font(.text(14)).foregroundStyle(p.quiet).multilineTextAlignment(.center)
                if store.totalStars > 0 {
                    Text("Puzles: \(store.totalStars) de \(Puzzle.maxStars) estrellas").font(.text(14)).foregroundStyle(p.quiet)
                }
                if store.endlessLevel > 1 {
                    Text("Sin fin: nivel \(store.endlessLevel)").font(.text(14)).foregroundStyle(p.quiet)
                }
                let dailyBest = store.dailyBest(for: today.key)
                if dailyBest > 0 {
                    Text("Mejor de hoy: \(formatScore(dailyBest))").font(.text(14)).foregroundStyle(p.quiet)
                }
            }
            .padding(.top, 24)
            Spacer()
            SmallButton(title: "Ajustes", icon: "gearshape.fill", action: onSettings)
        }
        .padding(24)
    }
}

/// Hoja con la esquina doblada y un punto de tinta: el icono del juego.
struct SheetIcon: View {
    @Environment(\.palette) private var p

    var body: some View {
        Canvas { ctx, size in
            let s = size.width
            let cut = s * 0.32
            var body = Path()
            body.addLines([CGPoint(x: 0, y: 0), CGPoint(x: s, y: 0), CGPoint(x: s, y: s - cut), CGPoint(x: s - cut, y: s), CGPoint(x: 0, y: s)])
            body.closeSubpath()
            var corner = Path()
            corner.addLines([CGPoint(x: s, y: s - cut), CGPoint(x: s - cut, y: s), CGPoint(x: s - cut, y: s - cut)])
            corner.closeSubpath()
            var shadow = ctx
            shadow.translateBy(x: 4, y: 7)
            shadow.fill(body, with: .color(.black.opacity(0.08)))
            ctx.fill(body, with: .color(p.paper))
            ctx.fill(corner, with: .color(p.flap))
            var edge = Path()
            edge.move(to: CGPoint(x: s, y: s - cut))
            edge.addLine(to: CGPoint(x: s - cut, y: s))
            ctx.stroke(edge, with: .color(p.creaseFold), lineWidth: 1.5)
            let r = s * 0.1
            ctx.fill(Path(ellipseIn: CGRect(x: s * 0.42 - r, y: s * 0.42 - r, width: r * 2, height: r * 2)), with: .color(p.accent))
        }
    }
}
