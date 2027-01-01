# Pliegue para iOS

Versión en SwiftUI del mismo juego que la app de Android ([olvera93/Pliegue](https://github.com/olvera93/Pliegue)): partida de 45 s, Reto diario con regla del día y modo Puzle con 48 hojas en cuatro capítulos y Sin fin.

## Abrirlo

1. En un Mac con Xcode 16 o posterior, abre `Pliegue.xcodeproj`.
2. Elige tu equipo en *Signing & Capabilities* del target Pliegue. Con una cuenta de Apple gratuita puedes instalarla en tu propio iPhone; para publicar en la App Store necesitas el Apple Developer Program.
3. Ejecuta en un simulador o en tu iPhone (iOS 17 o superior).

El proyecto usa una carpeta sincronizada: cualquier archivo que añadas dentro de `Pliegue/` entra solo en el proyecto.

## Estructura

```
.
├── Pliegue.xcodeproj
├── PliegueCore/        Paquete Swift con las reglas, sin UIKit ni SwiftUI
│   ├── Sources/PliegueCore/   Vec2, FoldMath, FoldResolver, SheetGenerator, Scoring,
│   │                          GameEngine, Daily, Puzzle, Chapter1 a Chapter3 (12 hojas cada uno)
│   └── Tests/PliegueCoreTests/
└── Pliegue/            App en SwiftUI
    ├── PliegueApp.swift      entrada y navegación entre pantallas
    ├── GameModel.swift       une el motor con la interfaz; bucle con CADisplayLink
    ├── GameView.swift        partida: marcador, hoja con gestos y resultados
    ├── SheetRenderer.swift   dibujo de la hoja con Canvas
    ├── HomeView.swift  PuzzleSelectView.swift  SettingsView.swift
    ├── Store.swift           récords, medallas, estrellas y ajustes (UserDefaults)
    ├── Feedback.swift        sonidos (AVAudioPlayer) y vibración
    ├── Theme.swift  Components.swift  FontLoader.swift
    ├── Assets.xcassets       icono
    └── Resources/            fuentes Inter y sonidos
```

## Pruebas

```
cd PliegueCore
swift test
```

Comprueban la geometría del doblez, la puntuación, que toda hoja generada tiene solución (500 semillas), las reglas del Reto diario y que cada hoja del Puzle se resuelve exactamente en su mínimo de dobleces. También se pueden ejecutar desde Xcode abriendo `PliegueCore/Package.swift`.

## Idiomas

Español (idioma base), inglés y francés, en `Pliegue/Localizable.xcstrings`. Los textos que vienen del motor (títulos y pistas de las hojas, reglas del día, medallas) se traducen con `loc()` usando la frase en español como clave; si añades una hoja o una regla, añade también su traducción al catálogo. Los números usan el formato del idioma del teléfono (2.030, 2,030 o 2 030).

Para probar otro idioma sin cambiar el del iPhone: *Product > Scheme > Edit Scheme… > Run > Options > App Language*.

## Diferencias con Android

- **Generador de números al azar propio** (SplitMix64), para que una semilla dé siempre la misma hoja en cualquier versión de iOS. Por eso el Reto diario de un mismo día es igual en todos los iPhone, pero no coincide con la hoja de Android. La regla del día sí coincide.
- **Animaciones calculadas a partir del reloj** dentro de un `TimelineView`, en lugar de animaciones de Compose.
- **Fuentes registradas al arrancar** con CoreText, sin tocar el Info.plist.

## Antes de publicar

- Revisa el identificador `com.olvera93.pliegue` en la configuración del target.
- La app no recoge datos: en la ficha de privacidad de la App Store se declara «Sin recopilación de datos».
- La tipografía Inter va incluida con su licencia SIL OFL 1.1 (`licenses/Inter-OFL.txt`).

## Contexto

`docs/CONTEXTO.md` recoge las decisiones de diseño, las reglas y los pendientes de todo el proyecto, incluida la versión de Android.

## Soporte y privacidad

- [SUPPORT.md](SUPPORT.md): URL de soporte para la App Store.
- [PRIVACY.md](PRIVACY.md): política de privacidad (la app no recopila datos).
