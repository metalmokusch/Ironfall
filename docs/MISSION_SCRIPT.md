# Veyra Descent | Radio Script

## Dramatic premise

Kestrel Wing is the first assault element sent against Veyra. The surface relay is ranging the follow-on landing wave; the player must survive the orbital drop, break the raider screen, and reach the assault beacon before the second wave arrives. The four-minute run moves from a violent ejection through eight authored wreck fields and six close shooting engagements, then into atmospheric drag and a final landing choice. The setting, callsigns, dialogue, and events are original.

All times are mission elapsed time. Primary lines are triggered by `MISSION_BEATS`; inter-unit exchanges are independently timecoded in `RADIO_CHATTER`. Each of the six crossing targets is visual-only and has no collision volume.

## Mission timeline

| Time | Beat / transmission |
|---|---|
| 00:00 | VALE: Kestrel Wing, target Veyra. Blind the surface relay; the second wave follows our beacon. |
| 00:05 | VALE: Locks green. Lead on my mark. Three. Two. |
| 00:08 | VALE: Mark—eject! The carrier took a rail hit. No one waits for the hangar. |
| 00:15 | ROOK: All eight clear. Stay on my lamp; we land together. |
| 00:17.5 | MOTH: Veyra's relay is ranging the landers, not the fighters. |
| 00:22 | ROOK: Then we blind it. Eight down, eight together. |
| 00:26 | VALE: Your controls are live. The relay is ranging us; never hold a straight line. |
| 00:30 | ROOK: Veyra fills the visor. Relay fire is walking toward the second wave; keep moving. |
| 00:36 | VALE: Aster's spine split across our path. Climb through the cyan seam. |
| 00:45 | GUNNER: Raider crossing your sightline. F to fire; don't let it mark the wing. |
| 00:46–00:52 | **RAIDER SCOUT** crosses the reticle. Center the sight and press **F**. |
| 00:53 | SABLE: Burning interceptor above you. Drop low before the second pass. |
| 01:02 | VALE: Cut through the broken wing. The relay is tracking our corrections. |
| 01:12 | ASH: Cutter crossing from starboard. Track it and fire before it rolls away. |
| 01:12–01:18 | **CUTTER** crosses the reticle. |
| 01:20 | VALE: The surface battery is ranging every burst. Never give it a straight line. |
| 01:28 | PAX: Fragment shear high right. Break right and low. |
| 01:35 | ROOK: MOTH's return is gone. I still see her beacon. Nobody turns back. |
| 01:38–01:44 | **SPOTTER DRONE** crosses the reticle while Moth's signal drops. |
| 01:43 | SABLE: Aster's drive is venting into the drop. Stay off the hot side. |
| 01:54 | VALE: Core fragments ahead. Take the left-up seam now. |
| 02:04–02:10 | **GUNSHIP PICKET** crosses low. Take the shot before it reaches the wing. |
| 02:12 | ROOK: Cargo rack let go. Canisters are rolling into the column. |
| 02:20 | PAX: Climb right over the spill; the rack is breaking apart. |
| 02:30–02:36 | **LOCK-ON DRONE** crosses during the first hard atmospheric buffeting. |
| 02:38 | ROOK: Break low-left or that armor plate takes the whole wing. |
| 02:56–03:02 | **RELAY SKIMMER** crosses. Destroy it to break the lock on the landing beacon. |
| 03:04 | MOTH: I'm back. I found the relay's blind interval. Sending the key. |
| 03:10 | ROOK: Live reactor cage turning toward us. Climb right before it sweeps the beacon. |
| 03:25 | MOTH: Relay key sent. Beacon is clear; bring the second wave through. |
| 03:28 | VALE: Last lander broke over approach. Drop under the cockpit and hold course. |
| 03:38 | CONTROL: Blue is clean; amber is hard and shorter. Choose your line. |
| 03:49 | ROOK: No more corrections after the last marker. Commit. |
| 03:55 | CONTROL: Impact registered. Landing dialogue branches on the corridor and suit integrity. |
| 03:57 | VALE: Kestrel Wing, sound off. |

## Impact and aftermath branches

At 03:55, the impact line reflects the player's landing state:

- **CLEAN:** CONTROL — Clean touchdown. Beacon is green; second wave, descend.
- **HARD:** ROOK — Hard impact! You're upright. Beacon is blinking—follow the marker.
- **DAMAGED:** VALE — Ugly landing. Integrity is low, but the beacon still transmits.
- **FAILED:** CONTROL — Lead telemetry is gone. Abort deployment; recovery team, mark the site.

At 03:57, the squad responds to that same outcome:

- **CLEAN:** MOTH — All eight on the ground, lead. You opened the window. They're coming through.
- **HARD:** ROOK — Your landing bent the beacon. It's still transmitting. I'm moving to you.
- **DAMAGED:** VALE — Hold position. Search team is riding your signal.
- **FAILED:** VALE — Lead suit is dark. We lost the first push. Rescue wave is inbound.

## Runtime and control hooks

- At 01:35, Moth's telemetry dims and her suit separates from the wing. At 03:04, her signal returns and she eases back into formation; the beacon fades planetary fire over twelve seconds.
- The atmosphere builds from 02:30, and the landing deck becomes visible at 03:25. The final corridor begins at 03:38; touchdown is at 03:55.
- A/D or left/right steers laterally. W/Up moves up; S/Down moves down. Shift applies correction, Space stabilizes, and **F** fires during the six marked crossing windows.
- Successful shots destroy the target and earn a squad response. A target that escapes chips six integrity points; misses never add physics contacts or collide with the player.
- Timed exchanges update the radio subtitle as well as local TTS, so the story remains legible with audio muted.

## Radio treatment and current limit

Speakers use distinct system voice IDs when the host provides them, plus per-callsign pitch and rate profiles. Short generated squelch/crackle bursts pass through a low-pass/lo-fi `RadioFX` bus during transmissions; there is no continuous static bed. Godot's `DisplayServer.tts_speak` is host-system speech rather than an `AudioStreamPlayer`, so the bus cannot filter the speech waveform itself. The current effect is a radio-textured TTS presentation, not a true narrow-band/bit-crushed voice; replacing it with fully processed recorded or game-generated voices remains a later audio-production step.
