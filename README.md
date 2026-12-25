# Neon Drift: Kiyomachi

An original third-person city-exploration game for iPhone. You play a nighttime
courier and visual scout in Kiyomachi, a fictional coastal neon metropolis —
walking and running through rain-lit streets, restoring public neon, delivering
small things for neighbours, and finding places worth standing in.

No driving, no combat, no crime. Everything in it is original.

## Requirements

- Xcode 26.6 or later
- iOS 18.0+ target device or simulator
- macOS 26 or later

## Build and run

```bash
open NeonDrift.xcodeproj
```

Select the **NeonDrift** scheme and an iPhone simulator, then Run. The game is
landscape-only; rotate the simulator with ⌘← if it opens portrait.

From the command line:

```bash
./Scripts/build.sh
```

This prints only errors, warnings and the result line. `./Scripts/build.sh device`
builds for a physical iPhone; `./Scripts/build.sh clean` cleans first.

## Languages

English (default), 简体中文, 日本語, Español. Switch in Settings — it applies
immediately with no relaunch. Every player-facing string is a key in all four
`.strings` files; a DEBUG launch audit reports any drift between them.

## Project layout

| Folder | Contents |
|---|---|
| `NeonDrift/App` | Entry point, screen router, iOS lifecycle |
| `NeonDrift/Rendering` | RealityKit host (`ARView`, non-AR) |
| `NeonDrift/Settings` | Preferences and graphics presets |
| `NeonDrift/SaveSystem` | Versioned player profile, atomic saves |
| `NeonDrift/Localization` | Runtime language switching + audit |
| `NeonDrift/UI` | SwiftUI screens and shared components |
| `NeonDrift/Resources` | Four `.lproj` bundles, asset catalog |
| `Documentation` | Build order and phase log |

The Xcode project uses synchronized file groups: new Swift files under
`NeonDrift/` are picked up automatically, with no project-file editing.

## Development status

Phase 0 of 13 complete. See `Documentation/PHASE_LOG.md` for what works, what is
known-broken, and what comes next; `Documentation/BUILD_ORDER.md` for the plan.

## Made with

Built with [Claude Code](https://claude.com/claude-code), an AI coding tool, from my ideas and direction.

## License

The code is under the [GNU GPL v3](LICENSE). The app's name and icon aren't part of that license, so please use your own if you publish a version.
