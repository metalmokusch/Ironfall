# Decision log
## Approved by owner (conversation)
- IRONFALL prioritizes interactive cinematic experience over skill-focused game mechanics.
- All fictional setting, characters, designs, terminology, and staged events must be original and unaffiliated with existing franchises.
- Player character direction is an original powered military combat suit, not generic astronaut gear or a recognizable third-party design.
- Development workflow: one human-in-the-loop, no hand-written coding expected from owner, VS Code + GitHub Copilot, token/request efficiency as a key constraint.
- M0 pins the locally verified stable patch Godot 4.8.stable.official.6b1d9928d.
- Owner request (2026-12-28): use physics-driven operator movement and only authored, telegraphed Area3D threat volumes for damage; resolve each contact once and debounce impacts, while fighters and loose props remain visual-only.
- Owner request (2026-12-28): expand steering to the horizontal/vertical plane, raise sustained drop speed to 12 km/s, keep a reduced-motion-aware cinematic camera shake throughout the mission, and give the suit visual-only spring overshoot.
- Owner request (2026-12-28): keep the target planet visible and growing during the drop, retain the allied squad in view, replace blocky orange ejection traffic with armored capsule silhouettes, and keep ships on plausible paths without incidental player contact.
- Owner request (2026-12-28): blend to a helmet-mounted first-person camera at the control handoff and use a full-screen HUD that tracks authored world targets and the safe landing course.
- Owner request: give the descent an original, timecoded assault narrative with inter-unit radio chatter, visible squad-state changes, and landing-outcome-specific aftermath.
## Proposed pending explicit acceptance of v1.1 package
- Simplified assisted controls replace mandatory six-axis mastery.
- Two primary visible suit resources for first playable prototype.
- Revised M0–M7 cinematic-first roadmap.
- Desktop-first prototyping; mobile remains target but not parallel first implementation.
## Open
- CI availability for Godot 4.8.stable.official.6b1d9928d.
- Exact supported mobile device tiers and performance measurements.
- Gameplay feel and cinematic impact from real playtests.
