import CoreText
import Foundation

/// Registra las fuentes Inter incluidas en la app, sin tocar el Info.plist.
enum FontLoader {
    static func registerAll() {
        for name in ["Inter-Regular", "Inter-Medium", "Inter-SemiBold", "InterDisplay-Light"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "otf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
