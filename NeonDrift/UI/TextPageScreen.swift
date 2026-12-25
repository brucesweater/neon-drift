import SwiftUI

/// Shared layout for the read-only pages — Help, Credits, and the character
/// select placeholder until S06 fills it in.
struct TextPageScreen: View {

    let titleKey: String
    let bodyKey: String
    var accent: Color = Palette.neonCyan

    @EnvironmentObject private var settings: GameSettings
    @EnvironmentObject private var l10n: L10n

    var body: some View {
        ZStack {
            Palette.wetAsphalt.ignoresSafeArea()

            GameFrame {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        BackButton()
                        Text(l10n(titleKey))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(Palette.mist)
                        Spacer()
                    }

                    ScrollView(.vertical, showsIndicators: true) {
                        Text(l10n(bodyKey))
                            .font(.system(size: 14))
                            .foregroundStyle(Palette.mistDim)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: 620, alignment: .leading)
                            .padding(.bottom, 20)
                    }
                    Spacer(minLength: 0)
                }
                .scaleEffect(settings.textScale, anchor: .topLeading)
            }
        }
    }
}
