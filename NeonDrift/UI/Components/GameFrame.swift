import SwiftUI

/// Landscape-safe container.
///
/// Keeps content clear of the Dynamic Island, the camera housing, the rounded
/// corners and the home indicator on every iPhone size, while letting the
/// background art run edge to edge behind it.
struct GameFrame<Content: View>: View {

    @ViewBuilder var content: Content

    var body: some View {
        // Deliberately does NOT ignore the safe area: this container is already
        // inset by the system, so the Dynamic Island, the camera housing, the
        // rounded corners and the home indicator are all excluded before we add
        // our own margin on top. Backgrounds ignore the safe area separately so
        // artwork still runs edge to edge behind this.
        GeometryReader { proxy in
            content
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
    }
}

/// The rain-lit palette. Every screen pulls colour from here so the look stays
/// consistent as the UI grows.
enum Palette {
    static let deepNight   = Color(red: 0.024, green: 0.039, blue: 0.078)
    static let wetAsphalt  = Color(red: 0.055, green: 0.071, blue: 0.114)
    static let neonCyan    = Color(red: 0.184, green: 0.816, blue: 0.902)
    static let neonMagenta = Color(red: 0.949, green: 0.310, blue: 0.616)
    static let lanternAmber = Color(red: 0.980, green: 0.706, blue: 0.353)
    static let mist        = Color(red: 0.741, green: 0.792, blue: 0.859)
    static let mistDim     = Color(red: 0.475, green: 0.529, blue: 0.604)
}
