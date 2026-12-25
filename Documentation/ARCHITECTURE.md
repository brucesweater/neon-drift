# Architecture

## Rendering

SwiftUI owns the screen. The 3D world is a `UIViewRepresentable` wrapping
`ARView` with `cameraMode = .nonAR` — a plain 3D renderer with no ARKit session
and no camera permission prompt.

**Why not `RealityView`?** Probed directly against the iOS 26.5 SDK interfaces in
S01:

| | `RealityView` | `ARView(.nonAR)` |
|---|---|---|
| `renderCallbacks.postProcess` | absent | present |
| `CustomMaterial` (Metal surface shaders) | — | supported |

Bloom, colour grading and wet-road shaders all depend on those two. The decision
is load-bearing: reversing it after S18 would mean rewriting the visual layer.

`GameRenderView` installs a post-process passthrough blit today. S18 replaces the
blit body with the real bloom + grade chain; the plumbing is already proven.

## State

Four `ObservableObject`s injected at the root:

- **`GameSettings`** — player preferences. Codable snapshot in `UserDefaults`,
  written on every change so nothing is lost to a force-quit.
- **`SaveManager`** — the player profile. Versioned, atomic JSON in Application
  Support. A corrupt file logs and starts clean rather than blocking launch.
- **`AppRouter`** — current screen and paused state.
- **`L10n`** — resolves strings against an explicitly chosen `.lproj` bundle.

## Data-driven by design

`GraphicsPreset` resolves to a `RenderBudget` value (particle counts, pool sizes,
draw distance, shadow and reflection flags). Scalable systems read the budget
rather than branching on the preset, so adding a tier means adding data, not
`if` statements. The same pattern is intended for districts, missions,
NPC routes, weather presets and audio zones as those arrive.

## Localization

`NSLocalizedString` follows the device locale, which would make in-app language
switching impossible. Instead `L10n` holds a `Bundle` for the chosen language and
looks strings up against it, falling back to English, then to the raw key. A raw
key visible in the UI therefore means a missing entry — and `LocalizationAudit`
reports those at launch in DEBUG builds rather than letting them ship.

## Lifecycle

`scenePhase` drives pause and save. Progress is written on the way **out**
(inactive/background) and never on the way in, so resuming can neither duplicate
nor roll back state.

## Safe area

`GameFrame` deliberately does *not* ignore the safe area — it sits inside the
system insets and adds margin, keeping content clear of the Dynamic Island,
camera housing, rounded corners and home indicator. Backgrounds ignore the safe
area separately so artwork still runs edge to edge.

Applying `.ignoresSafeArea()` to a `GeometryReader` zeroes its reported
`safeAreaInsets`. That mistake put menu text under the Dynamic Island in S01.
