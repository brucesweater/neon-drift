import Foundation

/// Quality tiers. Scalable systems read their numbers from `budget` rather than
/// branching on the preset, so later phases add fields instead of `if` ladders.
enum GraphicsPreset: String, CaseIterable, Codable, Identifiable, Sendable {
    case batterySaver
    case balanced
    case cinematic

    var id: String { rawValue }

    /// Balanced is the default by design — never Cinematic.
    static let fallbackDefault: GraphicsPreset = .balanced

    var nameKey: String   { "settings.graphics.\(rawValue)" }
    var detailKey: String { "settings.graphics.\(rawValue).detail" }

    var budget: RenderBudget {
        switch self {
        case .batterySaver:
            return RenderBudget(rainParticles: 220,  pedestrianPool: 12, trafficPool: 6,
                                drawDistance: 90,  shadowsEnabled: false, bloomEnabled: false,
                                reflections: .off,            fog: .low,    targetFrameRate: 30)
        case .balanced:
            return RenderBudget(rainParticles: 650,  pedestrianPool: 28, trafficPool: 14,
                                drawDistance: 150, shadowsEnabled: true,  bloomEnabled: true,
                                reflections: .heroProbes,     fog: .medium, targetFrameRate: 60)
        case .cinematic:
            return RenderBudget(rainParticles: 1400, pedestrianPool: 46, trafficPool: 24,
                                drawDistance: 220, shadowsEnabled: true,  bloomEnabled: true,
                                reflections: .heroProbesHiRes, fog: .high,  targetFrameRate: 60)
        }
    }
}

/// The concrete numbers a preset resolves to. Provisional until measured on a
/// physical iPhone in S19 — these are starting points, not verified budgets.
struct RenderBudget: Sendable, Equatable {
    enum Reflections: Sendable { case off, heroProbes, heroProbesHiRes }
    enum Fog: Sendable         { case low, medium, high }

    let rainParticles: Int
    let pedestrianPool: Int
    let trafficPool: Int
    let drawDistance: Float
    let shadowsEnabled: Bool
    let bloomEnabled: Bool
    let reflections: Reflections
    let fog: Fog
    let targetFrameRate: Int
}
