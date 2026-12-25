import SwiftUI

struct MainMenuScreen: View {

    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var settings: GameSettings
    @EnvironmentObject private var save: SaveManager
    @EnvironmentObject private var l10n: L10n

    @State private var confirmingNewGame = false

    var body: some View {
        ZStack {
            CityBackdrop()

            GameFrame {
                VStack(alignment: .leading, spacing: 0) {
                    TitleWordmark(compact: true)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                MenuButton(title: l10n("menu.newGame"), prominent: true) {
                                    Haptics.play(.medium)
                                    // Only ask when there is something to lose.
                                    if save.hasSavedGame { confirmingNewGame = true } else { beginNewGame() }
                                }
                                if save.hasSavedGame {
                                    MenuButton(title: l10n("menu.continue"),
                                               tint: Palette.lanternAmber) {
                                        Haptics.play(.medium)
                                    }
                                }
                            }
                            HStack(spacing: 10) {
                                MenuButton(title: l10n("menu.characterSelect"),
                                           tint: Palette.neonMagenta) {
                                    Haptics.play(.light); router.go(to: .characterSelect)
                                }
                                MenuButton(title: l10n("menu.settings"), tint: Palette.mist) {
                                    Haptics.play(.light); router.go(to: .settings)
                                }
                            }
                            HStack(spacing: 10) {
                                MenuButton(title: l10n("menu.help"), tint: Palette.mistDim) {
                                    Haptics.play(.light); router.go(to: .help)
                                }
                                MenuButton(title: l10n("menu.credits"), tint: Palette.mistDim) {
                                    Haptics.play(.light); router.go(to: .credits)
                                }
                            }
                        }
                        .padding(.vertical, 14)
                    }
                    Spacer(minLength: 0)
                }
                .scaleEffect(settings.textScale, anchor: .topLeading)
            }
        }
        .alert(l10n("menu.newGame.confirmTitle"), isPresented: $confirmingNewGame) {
            Button(l10n("common.cancel"), role: .cancel) { }
            Button(l10n("common.start"), role: .destructive) { beginNewGame() }
        } message: {
            Text(l10n("menu.newGame.confirmBody"))
        }
    }

    private func beginNewGame() {
        save.startNewProfile()
        router.go(to: .characterSelect)
    }
}
