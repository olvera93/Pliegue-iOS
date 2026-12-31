import SwiftUI

struct SettingsView: View {
    let model: GameModel
    let ads: HintAds
    let onBack: () -> Void
    @Environment(\.palette) private var p
    @State private var confirmReset = false
    @State private var name = ""
    @State private var privacyOptions = false

    var body: some View {
        let store = model.store
        VStack(alignment: .leading, spacing: 0) {
            Text("Ajustes").font(.display(44)).foregroundStyle(p.ink).padding(.top, 24)
            VStack(spacing: 0) {
                HStack {
                    Text("Tu nombre").font(.text(18)).foregroundStyle(p.ink)
                    TextField("Tu nombre", text: $name)
                        .font(.text(18)).foregroundStyle(p.ink)
                        .multilineTextAlignment(.trailing)
                        .textContentType(.givenName)
                        .submitLabel(.done)
                }
                .padding(.vertical, 14)
                Toggle(isOn: Binding(get: { store.soundOn }, set: { store.setSound($0) })) {
                    Text("Sonido").font(.text(18)).foregroundStyle(p.ink)
                }
                .padding(.vertical, 14)
                Toggle(isOn: Binding(get: { store.hapticsOn }, set: { store.setHaptics($0) })) {
                    Text("Vibración").font(.text(18)).foregroundStyle(p.ink)
                }
                .padding(.vertical, 14)
            }
            .tint(p.accent)
            .padding(.top, 24)
            QuietButton(title: "Borrar récord y progreso") { confirmReset = true }
                .padding(.top, 24)
                .padding(.leading, -16)
            if privacyOptions {
                QuietButton(title: "Privacidad de los anuncios") { Task { await ads.showPrivacyOptions() } }
                    .padding(.leading, -16)
            }
            Spacer()
            VStack(spacing: 4) {
                QuietButton(title: "Volver", action: onBack)
                Text("Tipografía Inter · SIL Open Font License 1.1").font(.text(12)).foregroundStyle(p.quiet)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(24)
        .onAppear { name = store.playerName }
        .task { privacyOptions = await ads.needsPrivacyOptions() }
        // Se guarda al salir, para no recortar los espacios mientras se escribe.
        .onDisappear { if name != store.playerName { store.setPlayerName(name) } }
        .confirmationDialog("¿Borrar el récord, las medallas y las estrellas?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Borrar", role: .destructive) { store.resetProgress() }
            Button("Cancelar", role: .cancel) {}
        }
    }
}
