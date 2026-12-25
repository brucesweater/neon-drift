# Neon Drift: Kiyomachi

Original iPhone third-person city-exploration game. Rainy neon metropolis, walking
and running only. Built in 36 sessions — see `Documentation/BUILD_ORDER.md`.

## Session protocol

**One phase = one fresh conversation.** Never carry context between phases.

- Open a session with: *"Read CLAUDE.md and PHASE_LOG.md. We're on S07."*
- Close a session by appending to `Documentation/PHASE_LOG.md`, then stop.
- Build with `./Scripts/build.sh` — **never** run bare `xcodebuild` and read raw
  output. A raw log is 5,000–30,000 tokens; the script is ~400.
- Keep every Swift file under ~400 lines so one file is one cheap read.

## Technology — decided in S01, do not revisit casually

| Choice | Why |
|---|---|
| **`ARView` with `cameraMode = .nonAR`**, wrapped in `UIViewRepresentable` | Verified against the iOS 26.5 SDK: only `ARView` exposes `renderCallbacks.postProcess` (bloom, colour grading) and supports `CustomMaterial` (wet-road shaders). SwiftUI's `RealityView` has no post-process hook at all. |
| SwiftUI for all UI | Menus, HUD, settings, overlays composite over the ARView. |
| iOS 18.0 minimum, iOS 26.5 SDK | iPhone XS and later. Gives `BlendTreeAnimation`, `ImageBasedLightComponent`. |
| Swift 5 language mode | Avoids strict-concurrency friction with RealityKit's MainActor APIs. Revisit only if it starts costing more than it saves. |

Useful APIs already confirmed present: `CharacterControllerComponent.moveCharacter(by:deltaTime:relativeTo:collisionHandler:)`
(S03 does not hand-roll a controller), `BlendTreeAnimation`, `ParticleEmitterComponent`,
`ImageBasedLightComponent`.

## Project shape

The Xcode project uses **synchronized file groups**. Adding a Swift file to
`NeonDrift/` picks it up automatically — never hand-edit `project.pbxproj` to add
sources. `Info.plist` is a membership exception; leave it that way.

```
NeonDrift/
  App/           entry point, router, lifecycle
  Core/          haptics, shared utilities
  Rendering/     RealityKit host
  Settings/      preferences + graphics presets
  SaveSystem/    player profile, atomic save
  Localization/  L10n, language enum, DEBUG audit
  UI/            SwiftUI screens
  Resources/     4 × .lproj, Assets.xcassets
```

## Standing rules

- **Landscape only.** All UI inside `GameFrame`, which respects the safe area.
  Backgrounds ignore the safe area separately.
- **`.contentShape(Rectangle())` on every tappable row.** A `.clear` background is
  not hit-testable — this bit us in S01 and left settings rows dead to touch.
- **No hard-coded player-facing English.** Every visible string is a key in all
  four `.strings` files. `LocalizationAudit` fails loudly in DEBUG if they drift.
- **Four languages, always:** `en`, `zh-Hans`, `ja`, `es`. English is the default
  on first launch and is never auto-selected from device locale.
- **No player driving. No combat, crime, or weapons.** Cars are ambient only.
- **Everything original.** No real brands, real places, or other games' assets.
- Graphics default is **Balanced**, never Cinematic.
- Save on the way out (background/inactive), never on the way in.

## Dev affordances

```bash
./Scripts/build.sh                 # simulator build, filtered output
./Scripts/build.sh device          # generic iOS device build
./Scripts/build.sh clean           # clean, then build

# Jump straight to a screen (DEBUG only)
xcrun simctl launch <device> com.kiyomachi.neondrift -startScreen rendererCheck
xcrun simctl launch <device> com.kiyomachi.neondrift -startScreen settings
```

## Honesty rules

Never claim a physical-device test, a thermal measurement, or a frame-rate number
that was not actually taken on hardware. The simulator does not represent GPU
cost. Say what was tested and what was not.
