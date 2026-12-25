# Build order — 36 sessions

Interactive version: https://claude.ai/code/artifact/ddfb261f-9cae-4ff7-a741-edf895fceac7

One phase per fresh conversation. Each session ends with a filtered build, a
PHASE_LOG entry, and a stop. Effort is the Opus reasoning level to run at.

| # | Phase | Session | h | Effort |
|---|---|---|---|---|
| S01 | P0 | Project foundation and session protocol | 3 | high |
| S02 | P1 | Menu flow and title screen | 2 | medium |
| S03 | P2a | Character controller and camera | 3 | **xhigh** |
| S04 | P2b | First street art pass | 2.5 | medium |
| S05 | P2c | Interaction framework | 2 | high |
| S06 | P3a | Character selection | 2 | medium |
| S07 | P3b | Customization and camera modes | 2.5 | high |
| S08 | P4a | Mission system core | 2.5 | **xhigh** |
| S09 | P4b | Service Garage and Hikari Gate route | 2.5 | medium |
| S10 | P4c | First Night Walk complete → **vertical slice** | 2.5 | high |
| S11 | P5a | Main avenue and map boundaries | 2.5 | medium |
| S12 | P5b | Lantern Row | 2.5 | medium |
| S13 | P5c | Hoshino Arcade | 2.5 | medium |
| S14 | P5d | Aozora Waterfront | 2.5 | medium |
| S15 | P5e | Mizuki Garden and tower approach | 2.5 | medium |
| S16 | P5f | Sector streaming and landmarks → **district complete** | 3 | **xhigh** |
| S17 | P6a | Time of day and weather system | 2 | high |
| S18 | P6b | Wet roads, rain, steam and fog | 3 | **xhigh** |
| S19 | P6c | Quality presets and performance overlay | 2 | high |
| S20 | P6.5 | Opening cinematic → **look locked** | 3 | high |
| S21 | P7a | Pedestrian system | 3 | **xhigh** |
| S22 | P7b | Ambient traffic | 2.5 | high |
| S23 | P7c | Audio zones and city ambience | 2.5 | medium |
| S24 | P8a | Neon Signal — relay system | 2.5 | high |
| S25 | P8b | Neon Signal — content and polish | 2 | medium |
| S26 | P9a | Rainline Archive — route and timer | 2.5 | high |
| S27 | P9b | Rainline Archive — tower finale → **all missions** | 2.5 | high |
| S28 | P10a | Collectibles and discovery | 2.5 | medium |
| S29 | P10b | Mission log and garage customization | 2.5 | medium |
| S30 | P10c | Progression and save polish | 2.5 | high |
| S31 | P11a | Accessibility pass | 2.5 | high |
| S32 | P11b | Touch control refinement | 2 | medium |
| S33 | P11c | iPad layout and controller support | 2.5 | medium |
| S34 | P12a | Bug-fix pass | 2.5 | high |
| S35 | P12b | Performance, memory and thermal pass | 3 | **max** |
| S36 | P12c | Onboarding and documentation → **ship-ready** | 2 | low |

**~90 hours.** 12 weeks at 3 sessions/week; 8 weeks at 5/week.

## Structural changes from the original plan

1. **Opening cinematic moved from Phase 1 to S20.** Its thirteen beats need city
   geometry (S11–S16) and rain materials (S18). Built earlier, it gets built twice.
2. **Nine phases split into sub-sessions** so each fits the 45–150 minute rule.
3. **Asset track runs in parallel from week 1** — the rigged character is needed
   at S03, the third session of the project.

## Asset dependencies — not generated, must be supplied

| Asset | Needed by |
|---|---|
| Rigged humanoid + idle/walk/run/sprint/jump clips | **S03** |
| Four outfit variants with swappable material slots | S06 |
| Original ambient music (3–5 loops) | S23 |
| SFX library — rain, footsteps ×5 surfaces, traffic, train, crowd, UI | S23 |
| Original logo mark | S20 |
| A physical iPhone for performance work | S19, mandatory S35 |

Everything else — geometry, materials, VFX, procedural sign art, all UI, all four
localizations, all game logic — is generated in-project.
