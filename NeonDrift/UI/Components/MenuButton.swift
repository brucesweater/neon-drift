import SwiftUI

/// The one button style the menus use. Touch target is at least 44pt tall, and
/// the whole rectangle is tappable — not just the glyphs.
struct MenuButton: View {

    let title: String
    var tint: Color = Palette.neonCyan
    var prominent: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: prominent ? 16 : 15,
                              weight: prominent ? .bold : .semibold))
                .foregroundStyle(tint)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(minWidth: 132, minHeight: 44)
                .padding(.horizontal, 18)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(tint.opacity(prominent ? 0.16 : 0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(tint.opacity(prominent ? 0.75 : 0.40),
                                        lineWidth: prominent ? 1.5 : 1))
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Back control, consistent across every sub-screen.
struct BackButton: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var l10n: L10n

    var body: some View {
        Button {
            Haptics.play(.light)
            router.back()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                Text(l10n("menu.back")).font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(Palette.neonCyan)
            .frame(minHeight: 44)
            .padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 4)
                .stroke(Palette.neonCyan.opacity(0.45), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
