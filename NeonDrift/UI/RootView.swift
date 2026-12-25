import SwiftUI

struct RootView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var settings: GameSettings

    var body: some View {
        ZStack {
            Palette.deepNight.ignoresSafeArea()

            switch router.screen {
            case .tapToStart:
                TapToStartScreen()
            case .mainMenu:
                MainMenuScreen()
            case .characterSelect:
                TextPageScreen(titleKey: "characterSelect.title",
                               bodyKey: "characterSelect.placeholder",
                               accent: Palette.neonMagenta)
            case .settings:
                SettingsScreen()
            case .help:
                TextPageScreen(titleKey: "help.title", bodyKey: "help.body")
            case .credits:
                TextPageScreen(titleKey: "credits.title", bodyKey: "credits.body")
            case .rendererCheck:
                RendererCheckScreen()
            }
        }
        .animation(settings.reducedMotion ? nil : .easeInOut(duration: 0.25),
                   value: router.screen)
    }
}
