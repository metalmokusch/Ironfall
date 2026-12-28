# Technical Design v1.1
## Stack
Godot 4.x stable version verified locally and in CI before pinning; GDScript; Mobile renderer baseline subject to measurement. Desktop first on M1 MacBook Air 8 GB; later Windows/Linux and Android/iOS exports require explicit validation. Git and optional GitHub Actions for import/startup tests.

## Minimal architecture, grow on evidence
- MissionDirector: owns ordered authored beats, timing and phase transitions; supports skip and replay.
- PlayerDescentController: assisted camera-relative movement, thrust, stabilization and collision.
- CameraRig: framing, bounded shake, reduced-motion setting, control handoff.
- SuitState: integrity and reserve; later thermal/stability if justified.
- CueDirector: sound, radio, warnings and visual telegraphs triggered by events.
- FormationPresenter: near actors and mid/far instanced visual-only formations.
- LandingEvaluator: corridor choice and impact classification.

Use Resources for beat timing, movement tuning, hazards and quality presets. No generalized event bus or framework without need. Timeline must support interruption and deterministic event ordering. Never couple flight physics to cinematic animation tracks. For high-speed collision use validated swept checks. Maintain graceful fallback if a VFX layer is disabled.

## Early technical spikes
1. Verify Godot installed stable patch and headless import/startup.
2. Prototype camera-to-control handoff without snapping.
3. Measure fill-rate cost of atmospheric effects on named hardware.
4. Validate mobile input feasibility before committing to final interface.

## Implementation principle
Create only files needed by the current milestone. No speculative directories, managers or plugin stack. No performance claims without exported-build measurements.
