import SwiftUI

/// Settings, laid out for landscape iPhone.
///
/// Two scrolling columns so nothing important sits under the Dynamic Island or
/// the home indicator, and so the longer Spanish strings have room to wrap
/// rather than truncate.
struct SettingsScreen: View {

    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var settings: GameSettings
    @EnvironmentObject private var l10n: L10n

    var body: some View {
        ZStack {
            Palette.wetAsphalt.ignoresSafeArea()

            GameFrame {
                VStack(alignment: .leading, spacing: 14) {
                    header

                    ScrollView(.vertical, showsIndicators: true) {
                        HStack(alignment: .top, spacing: 26) {
                            VStack(alignment: .leading, spacing: 20) {
                                languageSection
                                graphicsSection
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 20) {
                                accessibilitySection
                                audioSection
                                resetButton
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.bottom, 20)
                    }
                }
                .scaleEffect(settings.textScale, anchor: .topLeading)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 14) {
            BackButton()

            Text(l10n("settings.title"))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Palette.mist)
            Spacer()
        }
    }

    // MARK: - Sections

    private var languageSection: some View {
        section("settings.section.language") {
            ForEach(AppLanguage.allCases) { language in
                Button {
                    Haptics.play(.light)
                    settings.language = language
                } label: {
                    HStack {
                        Text(l10n(language.nameKey))
                            .font(.system(size: 15, weight: settings.language == language ? .semibold : .regular))
                            .foregroundStyle(settings.language == language ? Palette.neonCyan : Palette.mist)
                        Spacer()
                        if settings.language == language {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Palette.neonCyan)
                        }
                    }
                    .padding(.vertical, 8).padding(.horizontal, 12)
                    .background(RoundedRectangle(cornerRadius: 4)
                        .fill(settings.language == language ? Palette.neonCyan.opacity(0.10) : .clear))
                    // A .clear background is not hit-testable, which would leave
                    // everything but the glyphs dead to touch. Claim the row.
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var graphicsSection: some View {
        section("settings.section.graphics") {
            ForEach(GraphicsPreset.allCases) { preset in
                Button {
                    Haptics.play(.light)
                    settings.graphicsPreset = preset
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(l10n(preset.nameKey))
                                .font(.system(size: 15, weight: settings.graphicsPreset == preset ? .semibold : .regular))
                                .foregroundStyle(settings.graphicsPreset == preset ? Palette.lanternAmber : Palette.mist)
                            Spacer()
                            if settings.graphicsPreset == preset {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(Palette.lanternAmber)
                            }
                        }
                        Text(l10n(preset.detailKey))
                            .font(.system(size: 11))
                            .foregroundStyle(Palette.mistDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 8).padding(.horizontal, 12)
                    .background(RoundedRectangle(cornerRadius: 4)
                        .fill(settings.graphicsPreset == preset ? Palette.lanternAmber.opacity(0.10) : .clear))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var accessibilitySection: some View {
        section("settings.section.accessibility") {
            toggle("settings.haptics",      isOn: $settings.hapticsEnabled)
            toggle("settings.reducedMotion", isOn: $settings.reducedMotion)
            toggle("settings.screenShake",   isOn: $settings.screenShakeEnabled)
            toggle("settings.subtitles",     isOn: $settings.subtitlesEnabled)
            toggle("settings.autoSprint",    isOn: $settings.autoSprint)
            toggle("settings.invertCameraY", isOn: $settings.invertCameraY)
            slider("settings.textScale",         value: $settings.textScale, range: 0.85...1.35)
            slider("settings.cameraSensitivity", value: $settings.cameraSensitivity)
            slider("settings.touchOpacity",      value: $settings.touchControlOpacity)
        }
    }

    private var audioSection: some View {
        section("settings.section.audio") {
            slider("settings.audio.master",   value: $settings.masterVolume)
            slider("settings.audio.music",    value: $settings.musicVolume)
            slider("settings.audio.effects",  value: $settings.effectsVolume)
            slider("settings.audio.ambience", value: $settings.ambienceVolume)
        }
    }

    private var resetButton: some View {
        Button {
            Haptics.play(.medium)
            settings.resetToDefaults()
        } label: {
            Text(l10n("settings.resetDefaults"))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.neonMagenta)
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 4)
                    .stroke(Palette.neonMagenta.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Building blocks

    private func section<Content: View>(_ titleKey: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(l10n(titleKey).uppercased())
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .kerning(1.4)
                .foregroundStyle(Palette.mistDim)
                .padding(.bottom, 2)
            content()
        }
    }

    private func toggle(_ key: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(l10n(key))
                .font(.system(size: 14))
                .foregroundStyle(Palette.mist)
                .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.neonCyan)
        .padding(.horizontal, 12)
    }

    private func slider(_ key: String,
                        value: Binding<Double>,
                        range: ClosedRange<Double> = 0...1) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(l10n(key))
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.mist)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Text(String(format: "%.0f%%", value.wrappedValue / range.upperBound * 100))
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(Palette.mistDim)
            }
            Slider(value: value, in: range)
                .tint(Palette.neonCyan)
        }
        .padding(.horizontal, 12)
    }
}
