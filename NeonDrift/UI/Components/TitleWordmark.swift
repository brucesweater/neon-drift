import SwiftUI

/// The logo lockup. A type-only mark stands in until original artwork exists —
/// it is deliberately good enough to ship if the artwork never arrives.
struct TitleWordmark: View {

    var compact = false
    @EnvironmentObject private var l10n: L10n

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(l10n("app.title"))
                .font(.system(size: compact ? 30 : 52, weight: .black, design: .rounded))
                .kerning(compact ? 3 : 6)
                .foregroundStyle(Palette.mist)
            Text(l10n("app.subtitle"))
                .font(.system(size: compact ? 17 : 30, weight: .light, design: .rounded))
                .kerning(compact ? 8 : 14)
                .foregroundStyle(Palette.neonCyan)
                .padding(.top, 2)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(l10n("app.title")) \(l10n("app.subtitle"))")
    }
}

/// Shared backdrop: the rain-lit gradient with a hint of the tower silhouette
/// that S15 replaces with real geometry.
struct CityBackdrop: View {
    var body: some View {
        LinearGradient(
            colors: [Palette.deepNight, Palette.wetAsphalt,
                     Color(red: 0.09, green: 0.06, blue: 0.14)],
            startPoint: .topLeading, endPoint: .bottomTrailing)
        .overlay(alignment: .trailing) {
            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [Palette.neonMagenta.opacity(0.16), .clear],
                                     startPoint: .bottom, endPoint: .top))
                .frame(width: 68)
                .padding(.trailing, 90)
                .padding(.top, 40)
                .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}
