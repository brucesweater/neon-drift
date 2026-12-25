import SwiftUI

/// The title card. S20 puts the cinematic opening ahead of this and lets a tap
/// skip straight here once it has been seen.
struct TapToStartScreen: View {

    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var settings: GameSettings
    @EnvironmentObject private var l10n: L10n

    @State private var promptVisible = true

    var body: some View {
        ZStack {
            CityBackdrop()

            GameFrame {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 0)
                    TitleWordmark()
                    Text(l10n("app.tagline"))
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.mistDim)
                        .padding(.top, 10)
                    Text(l10n("title.tapToStart"))
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .kerning(1.5)
                        .foregroundStyle(Palette.lanternAmber)
                        .opacity(promptVisible ? 1 : 0.25)
                        .padding(.top, 24)
                    Spacer(minLength: 0)
                    phaseBanner
                }
                .scaleEffect(settings.textScale, anchor: .leading)
            }
        }
        // The whole screen is the button — no hunting for a target.
        .contentShape(Rectangle())
        .onTapGesture { start() }
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(l10n("title.tapToStart"))
        .onAppear(perform: startPrompt)
    }

    private func start() {
        Haptics.play(.medium)
        settings.hasSeenOpening = true
        router.reset(to: .mainMenu)
    }

    private func startPrompt() {
        guard !settings.reducedMotion else {
            promptVisible = true
            return
        }
        withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
            promptVisible = false
        }
    }

    private var phaseBanner: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(l10n("phase.banner"))
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(Palette.neonCyan.opacity(0.9))
            Text(l10n("phase.detail"))
                .font(.system(size: 11))
                .foregroundStyle(Palette.mistDim)
        }
        .frame(maxWidth: 460, alignment: .leading)
    }
}
