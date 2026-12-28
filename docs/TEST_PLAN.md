# Test and acceptance v1.1
## Automated
- Headless import/startup; no parse errors.
- Sealed-tube hold, score fade-in during the tube, ejection/countdown timing, >22 km/s ejection peak, 12 km/s sustained speed (10x the former cruise), and continuous 26–30 second control blend.
- Launch-tube camera clearance; headfirst ejection, prerecorded release cue, continuously visible nearby suit companions, capsule-shaped drop traffic, continuous opposing fighter passes, instanced distant warbands, ship-to-ship fire, amber covering fire and planet-originating hostile fire through 3:55.
- Target planet is visible early, grows throughout the four-minute descent, and reaches the final approach; escort, distant-fighter and pod paths stay outside the player's steering envelope.
- Tapered weapon meshes use animated emissive banding; no continuous radio-static bed or star-like velocity streaks. Coherent-noise camera and suit movement, reduced-motion handling, and AI-assisted drift correction remain active after handoff.
- Eight authored debris windows run from 0:36 to 3:34, each with a cyan escape lane; only dedicated Area3D hazards and escaped raider fire can damage the suit.
- Six raiders cross the reticle between 0:46 and 3:02; F fires with a short cooldown, centered shots destroy targets, and a missed engagement costs six integrity without adding a collision object.
- W/Up increases vertical position and S/Down decreases it; physical-frame checks cover both signs.
- Each encounter has a distinct wreck/debris silhouette and an authored radio beat; no repeated warning gate stands in for a called-out shipwreck.
- The full-screen HUD keeps a center reticle between encounters and projects each authored threat and clear-course point onto its world position; off-screen targets get edge guidance. The compact range/course panel stays clear of the prompt and mission bar.
- At 3:55, the suit reaches the visual assault deck, stops falling, and transitions from first person to an exterior touchdown reveal; the HUD tracks the deck and selected lane.
- Timecoded squad chatter advances once per event; Moth's 1:35 callsign-loss / 3:04 recovery changes her telemetry and formation position, and the recovered beacon fades planetary fire.
- Landing dialogue is selected from clean, hard, damaged, and failed outcomes; radio cues use speaker profiles and short processed squelch bursts, never a continuous static bed.
- Suit breathing/heartbeat assets load and loop at dialogue-safe levels; stress changes their pitch and level. The procedural suit/atmosphere bed grows through atmospheric entry. Score imports, starts in the tube, loops through touchdown, and has documented CC BY attribution.
- Local radio TTS is louder than the former mix, and score level remains audible late in the descent; host TTS waveform filtering is an explicit platform limitation.
- CharacterBody3D movement over physics frames in both axes, correction-reserve cost, authored hazard-only overlap, one-hit-per-field damage, 1.25-second impact debounce, and springy visual suit lean/stretch without collision-body scaling.
- Camera blends into a helmet-mounted first-person view with the 0:30 handoff and follows the interpolated visual head position/attitude; it pulls back at touchdown. Continuous shake retains reduced-motion handling; ejection, 12 km/s descent, starfield framing, and landing follow remain active.
- Both debris-field consequences and clean-versus-hard corridor outcomes.
- Original four-minute mission script stays synchronized with `MISSION_BEATS`, `RADIO_CHATTER`, hazards, and shooting windows; runtime events change squad visibility, planetary fire, and impact/aftermath lines.
- Missing config handled with explicit diagnostics.

Current slice verification on Godot `4.8.stable.official.6b1d9928d` (macOS arm64):
`godot --headless --editor --path . --quit` imported the project and completed successfully.
`godot --headless --path . --script res://tests/test_playable_descent.gd` — 275 passed,
0 failed. `godot --headless --path . --quit-after 5` started the main scene and exited 0.
Interactive audio/visual playtesting remains separate; these automated results do not certify
perceived pacing, system-TTS voice quality, the radio-texture mix, mobile performance or an exported build.

Hazard meshes and battle actors are presentation-only. Only the eight authored Area3D volumes
monitor the operator's physics body; each volume applies at most one hit, with a 1.25-second
global debounce. These post-handoff hazards cross at the authored 12-unit/second descent speed;
revalidate collision thickness if that speed changes.

## Human visual/play tests
M1: opening alert is immediate, release effect reads as a forceful thruster burn, opposing fly-bys and companion suits are visible, the first wreck arrives at 0:36 and first raider crosses at 0:46, later threats keep changing the mission, tracer streams read clearly, debris passes feel fast but avoidable, camera remains comfortable, and M reduces motion.
M2: player understands each 2D escape cue and changes the outcome; physical steering and suit overshoot feel responsive, damage is limited to the matching visible wreck, and no contact causes repeated damage.
M3: first-run pacing and replay skip feel intentional.
M4: formations and fire imply scale without hiding hazards; control remains lively but readable through the fall; profile exported build.
M5: mission completes and all failure/retry paths work.
M6: first-person view clears the helmet and reflects believable suit motion; threat/deck reticles align to world objects and edge arrows point correctly; the compact panel remains legible; touchdown reveals the suit on the marked deck; audio balances on real speakers.
M7: keyboard/gamepad/touch and named mobile devices, subtitles, reduced shake, and platform-specific TTS/audio behavior.

## Reporting
Every test report records command, environment, observed result, pass/fail and untested items. Never claim success from an unexecuted test.
