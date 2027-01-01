import SwiftUI

/// Colores de las hojas de vidrio. `inks` son los de puntos y huecos; `panes`, los del vidrio ya pintado.
/// Azul, ámbar y verde, en ese orden.
struct GlassColors {
    let sheet: Color
    let flap: Color
    let crease: Color
    let edge: Color
    /// El plomo que separa los trozos del vitral.
    let lead: Color
    /// Borde y símbolo de los puntos, para que destaquen sobre el vidrio de su mismo color.
    let halo: Color
    let sheen: Color
    let inks: [Color]
    let panes: [Color]

    static let light = GlassColors(
        sheet: Color(hex: 0xE8EFEE), flap: Color(hex: 0xD5E0DF), crease: Color(hex: 0xB9C6C5),
        edge: Color(hex: 0x1E1D1B).opacity(0.35), lead: Color(hex: 0x2B2A27), halo: Color(hex: 0xF4F0E7),
        sheen: Color(hex: 0xFFFFFF).opacity(0.35),
        inks: [Color(hex: 0x2458B8), Color(hex: 0xB56A00), Color(hex: 0x1B7F52)],
        panes: [Color(hex: 0x5B93F0), Color(hex: 0xF5B83D), Color(hex: 0x4CC08A)]
    )

    static let dark = GlassColors(
        sheet: Color(hex: 0x1A2427), flap: Color(hex: 0x26343A), crease: Color(hex: 0x35464B),
        edge: Color(hex: 0xEDE8DE).opacity(0.35), lead: Color(hex: 0x121110), halo: Color(hex: 0x121110),
        sheen: Color(hex: 0xFFFFFF).opacity(0.06),
        inks: [Color(hex: 0x7FB0FF), Color(hex: 0xFFC24D), Color(hex: 0x5FDBA2)],
        panes: [Color(hex: 0x3F7BE0), Color(hex: 0xE09A1F), Color(hex: 0x2FA873)]
    )
}

struct Palette {
    let background: Color
    var paper: Color
    var flap: Color
    let ink: Color
    var crease: Color
    let creaseFold: Color
    let accent: Color
    let stain: Color
    let quiet: Color
    let glass: GlassColors

    /// La misma paleta con la hoja de vidrio en lugar de papel.
    var onGlass: Palette {
        var p = self
        p.paper = glass.sheet
        p.flap = glass.flap
        p.crease = glass.crease
        return p
    }

    static let light = Palette(
        background: Color(hex: 0xDCD4C5), paper: Color(hex: 0xF4F0E7), flap: Color(hex: 0xE8E0D0),
        ink: Color(hex: 0x1E1D1B), crease: Color(hex: 0xCBC3B4), creaseFold: Color(hex: 0xB9B0A0),
        accent: Color(hex: 0xD4532F), stain: Color(hex: 0x6B665E), quiet: Color(hex: 0x8A8479), glass: .light
    )

    static let dark = Palette(
        background: Color(hex: 0x121110), paper: Color(hex: 0x1B1A18), flap: Color(hex: 0x262421),
        ink: Color(hex: 0xEDE8DE), crease: Color(hex: 0x3A3732), creaseFold: Color(hex: 0x4A463F),
        accent: Color(hex: 0xE26B47), stain: Color(hex: 0x8C857A), quiet: Color(hex: 0x8F887C), glass: .dark
    )

    static func forScheme(_ scheme: ColorScheme) -> Palette { scheme == .dark ? dark : light }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette.light
}

extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

enum TextWeight {
    case regular, medium, semibold
}

extension Font {
    /// Inter Display Light: números grandes y títulos.
    static func display(_ size: CGFloat) -> Font { .custom("InterDisplay-Light", size: size) }

    /// Inter para el resto del texto.
    static func text(_ size: CGFloat, _ weight: TextWeight = .regular) -> Font {
        switch weight {
        case .regular: return .custom("Inter-Regular", size: size)
        case .medium: return .custom("Inter-Medium", size: size)
        case .semibold: return .custom("Inter-SemiBold", size: size)
        }
    }
}
