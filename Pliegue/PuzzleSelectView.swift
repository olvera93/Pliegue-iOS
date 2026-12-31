import PliegueCore
import SwiftUI

struct PuzzleSelectView: View {
    let model: GameModel
    let onPlay: (_ levelIndex: Int) -> Void
    let onBack: () -> Void
    @Environment(\.palette) private var p

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        let store = model.store
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Puzles").font(.display(44)).foregroundStyle(p.ink)
                    Spacer()
                    SmallButton(title: "Inicio", icon: "house.fill", action: onBack)
                }
                .padding(.top, 16)
                HStack(spacing: 8) {
                    StarRow(filled: 1, total: 1, size: 16)
                    Text("\(store.totalStars) de \(Puzzle.maxStars)").font(.text(15)).foregroundStyle(p.ink)
                }
                .padding(.top, 10)
                ForEach(Puzzle.chapters, id: \.name) { chapter in
                    Text(loc(chapter.name))
                        .font(.text(16)).foregroundStyle(p.quiet)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 28)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(chapter.range, id: \.self) { index in
                            LevelCell(level: Puzzle.levels[index], stars: store.stars(for: index), unlocked: store.isUnlocked(index)) {
                                onPlay(index)
                            }
                        }
                    }
                    .padding(.top, 12)
                }
                SmallButton(title: "Inicio", icon: "house.fill", action: onBack)
                    .frame(maxWidth: .infinity).padding(.top, 24)
            }
            .padding(24)
        }
    }
}

private struct LevelCell: View {
    let level: PuzzleLevel
    let stars: Int
    let unlocked: Bool
    let action: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        Button(action: action) {
            // La forma define el tamaño: ocupa todo el ancho de la columna y
            // su alto sale de la proporción. El número y las estrellas van encima.
            RoundedRectangle(cornerRadius: 16)
                .fill(unlocked ? p.paper : Color.clear)
                .overlay {
                    if !unlocked { RoundedRectangle(cornerRadius: 16).strokeBorder(p.quiet.opacity(0.3), lineWidth: 1.5) }
                }
                .aspectRatio(0.9, contentMode: .fit)
                .overlay {
                    VStack(spacing: 6) {
                        Text(verbatim: "\(level.number)").font(.display(32)).foregroundStyle(unlocked ? p.ink : p.quiet.opacity(0.6))
                        if unlocked {
                            StarRow(filled: stars, size: 12, spacing: 3)
                        } else {
                            Text("bloqueado").font(.text(11)).foregroundStyle(p.quiet)
                        }
                    }
                }
                .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .accessibilityLabel(unlocked ? Text("Jugar \(loc(level.title))") : Text("Hoja \(level.number) bloqueada"))
    }
}
