import SwiftUI

@main
struct PliegueApp: App {
    init() {
        FontLoader.registerAll()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

private enum Screen {
    case home, game, puzzles, settings
}

/// Navegación simple entre Inicio, Puzles, Juego y Ajustes.
struct RootView: View {
    @State private var model = GameModel()
    @State private var screen: Screen = .home
    /// Al salir de una partida se vuelve a la lista de puzles o al inicio, según de dónde se vino.
    @State private var playingPuzzle = false
    @State private var started = false
    @State private var feedback = Feedback()
    @State private var ads = HintAds()
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = Palette.forScheme(scheme)
        ZStack {
            palette.background.ignoresSafeArea()
            Group {
                switch screen {
                case .home:
                    HomeView(
                        model: model,
                        onPlay: { daily in
                            model.newGame(daily: daily)
                            playingPuzzle = false
                            go(.game)
                        },
                        onPuzzles: { go(.puzzles) },
                        onEndless: {
                            model.newEndless()
                            playingPuzzle = false
                            go(.game)
                        },
                        onSettings: { go(.settings) }
                    )
                case .puzzles:
                    PuzzleSelectView(
                        model: model,
                        onPlay: { index in
                            model.newPuzzle(index)
                            playingPuzzle = true
                            go(.game)
                        },
                        onBack: { go(.home) }
                    )
                case .game:
                    GameView(model: model) {
                        let toPuzzles = playingPuzzle && !model.isEndless
                        model.leave()
                        go(toPuzzles ? .puzzles : .home)
                    }
                case .settings:
                    SettingsView(model: model, ads: ads) { go(.home) }
                }
            }
            .transition(.opacity)
        }
        .environment(\.palette, palette)
        .onAppear(perform: start)
    }

    private func go(_ next: Screen) {
        withAnimation(.easeInOut(duration: 0.25)) { screen = next }
    }

    private func start() {
        guard !started else { return }
        started = true
        let feedbackCenter = feedback
        let gameModel = model
        let hintAds = ads
        gameModel.watchVideo = { stillWanted in await hintAds.watch(stillWanted) }
        gameModel.onEvent = { [weak gameModel] event in
            guard let gameModel else { return }
            feedbackCenter.handle(event, soundOn: gameModel.store.soundOn, hapticsOn: gameModel.store.hapticsOn)
        }
        // La primera vez se juega directamente: la primera partida hace de tutorial.
        if !model.store.tutorialDone {
            model.newGame(daily: false)
            playingPuzzle = false
            screen = .game
        }
    }
}
