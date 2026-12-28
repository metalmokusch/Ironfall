# Game Design v1.1
## Format
Single-player, four-minute authored interactive cinematic mission; offline. The opening is third-person, then the camera blends to a helmet-mounted first-person view as control is handed over at 0:30; it follows suit/head motion through the drop and pulls back for touchdown. One deployment, one original setting. Initial release ends after impact. No ground combat, multiplayer, open world or economy.

## Player verbs (prototype)
- Steer the horizontal and vertical flight plane with camera-relative assisted input; forward descent remains automatic.
- Fire at six crossing raiders during clearly signposted windows; centered hits destroy them, while an escape costs limited suit integrity.
- Apply short correction thruster impulse with limited reserve.
- Hold stabilize to reduce unwanted rotation at a cost or trade-off to tune.
- Choose/commit to a landing corridor when readable.
- Look around in safe phases; skip chamber on repeat runs.

## Control model
Assisted 3D descent with two-axis horizontal/vertical steering; W/Up moves up and S/Down moves down. F fires during combat windows. No mandatory manual pitch/yaw/roll. Camera and body orientation remain separate. The player must never lose orientation solely for spectacle. Optional advanced control is deferred. Keyboard/gamepad first; mobile input feasibility checked early but polished touch UI later.

## Cinematic agency contract
Every interactive segment must contain an understandable cue, a feasible response window, and an observable consequence. Scripted spectacle cannot override a valid player action without clear narrative justification. Use authored beats plus seeded variations, not fully procedural narrative.

## Mission narrative
The original Kestrel Wing assault targets Veyra: its surface relay is ranging the follow-on landing wave. The player descends with seven named allied suit pilots, evades eight authored wreck fields, and fights through six non-colliding raider crossings before reaching the relay approach beacon. Moth's signal drops during the fall, then returns with the relay's blind interval; the beacon suppresses planetary fire before the player chooses a clean or hard landing corridor. The complete four-minute radio script and outcome branches are in [MISSION_SCRIPT.md](./MISSION_SCRIPT.md).

## Descent navigation and landing
The full-screen HUD keeps a center flight reticle visible and projects target brackets onto authored wrecks, clear courses, and active combat targets; off-screen targets receive edge arrows. Combat guidance shows the target and fire status. A compact tactical panel identifies hazards, gives range/time to contact, and spells out the evade direction. The final approach tracks the assault deck and selected blue/clean or amber/hard lane. At 3:55, the suit reaches the marked surface deck and stops; a brief camera pullback reveals the deck and touchdown. Navigation, landing geometry, and raider targets are visual-only and do not add collision sources.

## MVP systems
- Integrity and correction reserve as the two visible/primary resources; escaping a raider crossing costs six integrity.
- Thermal and stability as automatic effects initially; promote to player-facing mechanics only if playtesting shows value.
- Simple hazard telegraphs and corridor outcomes: clean, hard, damaged, failed.
- Score optional and subordinate to dramatic outcome.

## First proof of concept: 60 seconds
Industrial launch chamber -> countdown -> ejection -> target planet already visible and steadily growing -> allied squad formation -> control handoff. The full descent ends at the planet surface. Keep formation actors visible and clear of the operator; only authored telegraphed hazards can damage the suit. Greybox assets and placeholder audio acceptable. Test whether pacing, scale and handoff are compelling. A separate 60–90-second playable descent prototype follows, with hazard, steering, resource choice and landing.

## Non-goals
Realistic orbital physics, full 6DOF mastery, elaborate RPG systems, simulated hundreds of AI soldiers, final art in early prototypes.
