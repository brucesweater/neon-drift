import SwiftUI

@main
struct NeonDriftApp: App {

    @StateObject private var settings = GameSettings()
    @StateObject private var save     = SaveManager()
    @StateObject private var router   = AppRouter()
    @StateObject private var l10n     = L10n()

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(save)
                .environmentObject(router)
                .environmentObject(l10n)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .task { bootstrap() }
                .onChange(of: settings.language) { _, newLanguage in
                    l10n.setLanguage(newLanguage)
                }
                .onChange(of: settings.hapticsEnabled) { _, enabled in
                    Haptics.configure(enabled: enabled)
                }
                .onChange(of: scenePhase) { _, phase in
                    handle(phase)
                }
        }
    }

    private func bootstrap() {
        l10n.setLanguage(settings.language)
        Haptics.configure(enabled: settings.hapticsEnabled)
        #if DEBUG
        LocalizationAudit.run()
        print("[Boot] Renderer: RealityKit ARView (.nonAR). Preset: \(settings.graphicsPreset.rawValue).")

        // Deterministic screen entry for automated checks and for jumping
        // straight to whatever a phase is working on:
        //   xcrun simctl launch <device> com.kiyomachi.neondrift -startScreen rendererCheck
        if let index = ProcessInfo.processInfo.arguments.firstIndex(of: "-startScreen"),
           index + 1 < ProcessInfo.processInfo.arguments.count {
            switch ProcessInfo.processInfo.arguments[index + 1] {
            case "rendererCheck": router.go(to: .rendererCheck)
            case "settings":      router.go(to: .settings)
            case "mainMenu":      router.reset(to: .mainMenu)
            case "characterSelect": router.go(to: .characterSelect)
            case "credits":       router.go(to: .credits)
            case "help":          router.go(to: .help)
            default:              break
            }
        }
        #endif
    }

    /// iOS lifecycle. Progress is written on the way out, never on the way in,
    /// so a resume can never duplicate or roll back state.
    private func handle(_ phase: ScenePhase) {
        switch phase {
        case .active:
            router.setPaused(false)
        case .inactive, .background:
            router.setPaused(true)
            if save.profile != nil { save.save() }
        @unknown default:
            router.setPaused(true)
        }
    }
}
