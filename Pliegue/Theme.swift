import SwiftUI

struct Palette {
    let background: Color
    let paper: Color
    let flap: Color
    let ink: Color
    let crease: Color
    let creaseFold: Color
    let accent: Color
    let stain: Color
    let quiet: Color

    static let light = Palette(
        background: Color(hex: 0xDCD4C5), paper: Color(hex: 0xF4F0E7), flap: Color(hex: 0xE8E0D0),
        ink: Color(hex: 0x1E1D1B), crease: Color(hex: 0xCBC3B4), creaseFold: Color(hex: 0xB9B0A0),
        accent: Color(hex: 0xD4532F), stain: Color(hex: 0x6B665E), quiet: Color(hex: 0x8A8479)
    )

    static let dark = Palette(
        background: Color(hex: 0x121110), paper: Color(hex: 0x1B1A18), flap: Color(hex: 0x262421),
        ink: Color(hex: 0xEDE8DE), crease: Color(hex: 0x3A3732), creaseFold: Color(hex: 0x4A463F),
        accent: Color(hex: 0xE26B47), stain: Color(hex: 0x8C857A), quiet: Color(hex: 0x8F887C)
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
