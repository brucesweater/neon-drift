import SwiftUI

/// Phase 0 verification surface: proves the RealityKit host renders, that the
/// post-process hook is reachable, and that SwiftUI overlays compose correctly
/// on top of it. Removed once real gameplay replaces it in S03.
struct RendererCheckScreen: View {

    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var l10n: L10n

    var body: some View {
        ZStack {
            GameRenderView()
                .ignoresSafeArea()

            GameFrame {
                VStack(alignment: .leading) {
                    BackButton()

                    Spacer()

                    Text(l10n("phase.renderer"))
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(Palette.mistDim)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
