import SwiftUI
import PliegueCore

/// Botón en forma de píldora: relleno de tinta si es el principal, solo contorno si no.
struct PillButton: View {
    let title: LocalizedStringKey
    var primary = true
    var width: CGFloat? = 240
    let action: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.text(18, .medium))
                .foregroundStyle(primary ? p.paper : p.ink)
                .frame(width: width)
                .padding(.horizontal, 36)
                .padding(.vertical, 16)
                .background {
                    if primary {
                        Capsule().fill(p.ink)
                    } else {
                        Capsule().strokeBorder(p.ink.opacity(0.3), lineWidth: 1.5)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct QuietButton: View {
    let title: LocalizedStringKey
    var enabled = true
    let action: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.text(16, .medium))
                .foregroundStyle(p.quiet.opacity(enabled ? 1 : 0.35))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.45
        let c = CGPoint(x: rect.midX, y: rect.midY + outer * 0.08)
        var path = Path()
        for k in 0..<10 {
            let r = k % 2 == 0 ? outer : inner
            let a = -Double.pi / 2 + Double(k) * Double.pi / 5
            let pt = CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a)))
            if k == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}

/// Fila de estrellas: rellenas en color de acento, vacías solo con contorno.
struct StarRow: View {
    let filled: Int
    var total = 3
    var size: CGFloat = 16
    var spacing: CGFloat = 4
    @Environment(\.palette) private var p

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<total, id: \.self) { i in
                if i < filled {
                    StarShape().fill(p.accent).frame(width: size, height: size)
                } else {
                    StarShape().stroke(p.quiet.opacity(0.6), lineWidth: 1.5).frame(width: size, height: size)
                }
            }
        }
    }
}

/// Puntuación con el separador de miles del idioma del teléfono: 2.030, 2,030 o 2 030.
func formatScore(_ value: Int) -> String {
    value.formatted(.number)
}

/// Multiplicador con el separador decimal del idioma: ×1,2 o ×1.2; ×2 sin decimales.
func formatMultiplier(_ m: Float) -> String {
    "×" + Double(m).formatted(.number.precision(.fractionLength(0...1)))
}

/// Traduce un texto que llega del motor (títulos y pistas de hojas, reglas del día).
/// Las claves están en español en Localizable.xcstrings.
func loc(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

/// «¡Bien hecho, Ana!», o «¡Bien hecho!» si no hay nombre.
func praiseText(perfect: Bool, name: String) -> String {
    if name.isEmpty { return perfect ? String(localized: "¡Perfecto!") : String(localized: "¡Bien hecho!") }
    return perfect ? String(localized: "¡Perfecto, \(name)!") : String(localized: "¡Bien hecho, \(name)!")
}

/// Felicitación con el nombre del jugador. La primera vez ofrece ponerlo; si dice que no, no insiste.
struct Praise: View {
    let store: Store
    let perfect: Bool
    @State private var asking = false
    @State private var draft = ""
    @Environment(\.palette) private var p

    var body: some View {
        VStack(spacing: 0) {
            Text(verbatim: praiseText(perfect: perfect, name: store.playerName))
                .font(.text(22, .semibold)).foregroundStyle(p.accent)
                .lineLimit(1).minimumScaleFactor(0.6)
            if store.playerName.isEmpty && !store.nameAsked {
                QuietButton(title: "¿Cómo te llamas?") { asking = true }
            }
        }
        .alert("¿Cómo te llamas?", isPresented: $asking) {
            TextField("Tu nombre", text: $draft).textContentType(.givenName)
            Button("Guardar") { store.setPlayerName(draft) }
            Button("Ahora no", role: .cancel) { store.skipName() }
        } message: {
            Text("Aparece cuando resuelves una hoja. Se guarda solo en tu iPhone.")
        }
    }
}

/// «Medalla de bronce», «Bronze medal», «Médaille de bronze»…
func medalText(_ medal: Medal) -> String {
    switch medal {
    case .bronze: return String(localized: "Medalla de bronce")
    case .silver: return String(localized: "Medalla de plata")
    case .gold: return String(localized: "Medalla de oro")
    }
}

/// «Faltan 470 para plata» y sus traducciones.
func missingText(_ missing: Int, for medal: Medal) -> String {
    let n = formatScore(missing)
    switch medal {
    case .bronze: return String(localized: "Faltan \(n) para bronce")
    case .silver: return String(localized: "Faltan \(n) para plata")
    case .gold: return String(localized: "Faltan \(n) para oro")
    }
}

func clamp01(_ x: Double) -> Double { min(max(x, 0), 1) }
func easeOut(_ t: Double) -> Double { let u = 1 - clamp01(t); return 1 - u * u * u }
func easeInOut(_ t: Double) -> Double {
    let x = clamp01(t)
    return x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2
}
