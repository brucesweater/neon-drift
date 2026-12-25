# Phase log

Append-only. Newest entry at the top. Each entry is the handoff to the next
session — write it before stopping.

---

## S02 · Phase 1 — Menu flow and title screen
**Date:** 2026-09-08 · **Status:** complete · **Build:** SUCCEEDED · **Tests:** 15 passed · **Effort:** medium

### Shipped
- **Unit-test target** (deferred from S01): 15 XCTest cases across localization
  parity, settings persistence and the save system. Runs via
  `xcodebuild test -scheme NeonDrift`.
- `AppRouter` rebuilt around a **navigation history stack** rather than a
  hard-coded parent per screen — this is what keeps Back from bouncing the
  player to the title card instead of the menu they came from.
- `TapToStartScreen`: whole screen is the tap target; prompt pulse is suppressed
  under Reduced Motion. Sets `hasSeenOpening` for S20's skip logic.
- `MainMenuScreen`: New Game, Continue (conditional), Choose Character, Settings,
  How to Play, Credits.
- **Destructive-action guard**: New Game asks for confirmation only when a save
  with real progress exists, and Cancel provably preserves it.
- `MenuButton` / `BackButton` / `TitleWordmark` / `CityBackdrop` / `TextPageScreen`
  extracted as shared components; every touch target is >= 44pt with an explicit
  `contentShape`.
- 13 new keys x 4 languages (54 keys each). Credits copy states the work is
  original and unaffiliated.

### Verified on iPhone 17 simulator
- Tap to Start -> Main Menu -> Character Select -> Back returns to **Main Menu**,
  not the title card.
- Continue is absent for a fresh profile and appears once real progress exists
  (verified by injecting `cityPulse` and reloading).
- New Game confirmation appears only with progress; Cancel left `cityPulse: 140`
  and the completed mission intact.
- Spanish throughout, including the alert.

### Known limitations
- **Continue does not resume anything yet** — it is wired to a haptic only.
  There is no gameplay scene until S03/S04.
- Character Select, Help and Credits are text placeholders by design.
- Main-menu buttons are wide (~175pt) and the layout is loose on the small
  screen. Fine, but S32 should tighten it.
- Still no physical-device testing: no frame-rate, battery or thermal data.
- App icon still an empty placeholder.

### Next
**S03 · Phase 2a — Character controller and camera.** Effort: **xhigh**. This is
the "does it feel good" session and everything downstream sits on it.
**Blocked without a rigged humanoid** (idle / walk / run / sprint / jump) as USDZ.
`CharacterControllerComponent.moveCharacter(...)` is confirmed available, so the
controller itself does not need hand-rolling.

---

## S01 · Phase 0 — Project foundation and session protocol
**Date:** 2026-09-07 · **Status:** complete · **Build:** SUCCEEDED · **Effort:** high

### Shipped
- Xcode project (`objectVersion 77`, synchronized file groups) + shared scheme.
  Adding Swift files needs no project-file edits.
- `ARView(.nonAR)` render host in `Rendering/GameRenderView.swift`, with a
  working post-process passthrough blit proving the S18 bloom hook.
- Settings: 16 preferences, Codable snapshot in UserDefaults, saved on every change.
- Graphics presets (Battery Saver / Balanced / Cinematic) resolving to a
  `RenderBudget` struct. Balanced is default.
- Save system: versioned `PlayerProfile`, atomic JSON write to Application Support,
  corrupt-save recovery that does not brick launch.
- Localization: 41 keys × 4 languages, explicit-bundle lookup with English
  fallback, in-app switching with no relaunch, DEBUG `LocalizationAudit`.
- Lifecycle: scenePhase → pause + save on background.
- `GameFrame` safe-area container, `Palette` colour system, title + settings screens.
- `Scripts/build.sh` filtered build, `-startScreen` launch argument.

### Verified on iPhone 17 simulator (iOS 26.5)
- Build succeeds, app launches, English is default on first launch.
- Japanese switching applies live; survives terminate + relaunch (persistence).
- Spanish (longest strings) renders without truncation.
- RealityKit renders geometry + lighting; SwiftUI composites over it. The
  post-process passthrough blit works — a broken hook would render black.

### Also verified on iPhone 16e simulator (small screen, 390x844)
- English default on a fresh install (separate container).
- Simplified Chinese renders correctly; CJK fonts fine in all sizes.
- Safe areas respected on a second device shape.

### Bugs found and fixed this session
1. `GameFrame` called `.ignoresSafeArea()` on its `GeometryReader`, which zeroes
   `proxy.safeAreaInsets` — content ran under the Dynamic Island ("New Game"
   rendered as "Jew Game"). Fixed by letting the container sit inside the safe area.
2. Settings rows used a `.clear` background, which is **not hit-testable** in
   SwiftUI. Only the glyphs responded to touch; the rest of the row was dead.
   Fixed with `.contentShape(Rectangle())`. Watch for this on every future row.

### Known limitations — carried forward
- ~~No unit-test target~~ — added in S02, 15 tests passing.
- **No physical-device testing.** No frame-rate, battery or thermal data exists.
  All `RenderBudget` numbers are provisional starting points, not measurements.
- **App icon is a placeholder.** Empty appiconset — supply artwork before any
  TestFlight build.
- Settings layout in landscape is functional but cramped; preset detail text
  wraps hard in the narrow column. Polish belongs in S32.
- On the 390x844 screen the settings columns overflow the viewport: the third
  graphics preset and the last slider sit below the fold. The ScrollView does
  scroll to them, but the density is poor. Real fix belongs in S32.

### Next
**S02 · Phase 1 — Menu flow and title screen.** Add the unit-test target first,
then Tap-to-Start, New Game / Continue flow, and the full menu structure. The
real cinematic opening stays at S20, after the city and rain materials exist.
