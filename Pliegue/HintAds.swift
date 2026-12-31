import AppTrackingTransparency
import Foundation
import GoogleMobileAds
import UserMessagingPlatform

/// Claves de AdMob. Mientras `production` sea nil, el botón de pista no aparece en la versión publicada.
/// Al tener la cuenta, hay que poner aquí la del bloque propio y en `Pliegue-Info.plist`
/// (GADApplicationIdentifier) la de la app, que ahora es la pública de prueba de Google.
private enum AdKeys {
    static let test = "ca-app-pub-3940256099942544/1712485313"
    static let production: String? = nil

    /// En desarrollo siempre se usan anuncios de prueba, para que Google no sancione la cuenta.
    static var hintUnit: String? {
        #if DEBUG
        return test
        #else
        return production
        #endif
    }
}

enum VideoOutcome {
    case earned
    /// El jugador lo cerró antes de tiempo.
    case skipped
    /// Sin conexión, sin permiso o sin anuncios disponibles.
    case unavailable
}

/// El video voluntario que da una pista. Nada de Google se inicia ni se conecta hasta que el jugador
/// lo pide por primera vez.
@MainActor
final class HintAds: NSObject, FullScreenContentDelegate {
    private static let usedKey = "ads_used"
    private var started = false
    private var ad: RewardedAd?
    private var earned = false
    private var waiting: CheckedContinuation<VideoOutcome, Never>?

    /// Falso en la versión publicada mientras no haya claves propias.
    nonisolated static var isAvailable: Bool { AdKeys.hintUnit != nil }

    /// Verdadero si alguna vez pidió un video. Solo entonces Ajustes consulta los permisos.
    var used: Bool { UserDefaults.standard.bool(forKey: Self.usedKey) }

    /// `stillWanted` se consulta con el video ya cargado: si el jugador siguió jugando o salió, no se enseña.
    func watch(_ stillWanted: @MainActor () -> Bool) async -> VideoOutcome {
        guard waiting == nil, let unit = AdKeys.hintUnit, await prepare() else { return .unavailable }
        do {
            let loaded = try await RewardedAd.load(with: unit, request: Request())
            guard stillWanted() else { return .skipped }
            loaded.fullScreenContentDelegate = self
            ad = loaded
            earned = false
            return await withCheckedContinuation { continuation in
                waiting = continuation
                loaded.present(from: nil) { [weak self] in self?.earned = true }
            }
        } catch {
            return .unavailable
        }
    }

    /// Permisos en el orden que piden Google y Apple: consentimiento donde la ley lo exige,
    /// luego seguimiento, y solo después el primer anuncio.
    private func prepare() async -> Bool {
        UserDefaults.standard.set(true, forKey: Self.usedKey)
        let consent = ConsentInformation.shared
        // Si falla la red, vale el permiso guardado de la vez anterior.
        try? await consent.requestConsentInfoUpdate(with: RequestParameters())
        try? await ConsentForm.loadAndPresentIfRequired(from: nil)
        guard consent.canRequestAds else { return false }
        if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
            _ = await ATTrackingManager.requestTrackingAuthorization()
        }
        if !started {
            started = true
            MobileAds.shared.start(completionHandler: nil)
        }
        return true
    }

    // MARK: - Opciones de privacidad

    /// Donde la ley lo pide, el jugador debe poder cambiar su decisión.
    func needsPrivacyOptions() async -> Bool {
        guard used else { return false }
        try? await ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters())
        return ConsentInformation.shared.privacyOptionsRequirementStatus == .required
    }

    func showPrivacyOptions() async {
        try? await ConsentForm.presentPrivacyOptionsForm(from: nil)
    }

    // MARK: - FullScreenContentDelegate

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        finish(earned ? .earned : .skipped)
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        finish(.unavailable)
    }

    private func finish(_ outcome: VideoOutcome) {
        ad = nil
        waiting?.resume(returning: outcome)
        waiting = nil
    }
}
