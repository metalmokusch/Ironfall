# IRONFALL

IRONFALL is an original, single-player cinematic orbital-descent game made with Godot 4.8. Pilot an armored assault suit through a collapsing orbital battle, protect the squad, engage crossing raiders, and reach a surface beacon before the follow-on force arrives.

The four-minute mission combines assisted two-axis movement, telegraphed wreck hazards, six optional shooting engagements, squad radio traffic, and a branching landing outcome. The setting, characters, writing, and procedural game geometry are original.

## Run

1. Install [Godot 4.8](https://godotengine.org/download/).
2. Open `project.godot` in Godot and run the main scene, or launch from this directory:

   ```sh
   godot --path .
   ```

## Controls

| Input | Action |
|---|---|
| A / D or Left / Right | Steer left / right |
| W / Up; S / Down | Move up; move down |
| Shift | Correction thrusters |
| Space | Stabilize |
| F | Fire during a marked raider crossing |
| M | Toggle reduced camera motion |
| Enter / Escape | Pause |
| R | Replay from the control handoff |
| Tab | Skip the launch chamber on replay |

## Tests

Run the headless gameplay regression test with:

```sh
godot --headless --path . --script res://tests/test_playable_descent.gd
```

## Licensing and credits

Original project code and original project content are licensed under the [MIT License](./LICENSE). Third-party media keeps its own terms; see [THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md) for per-file sources, creators, licenses, and required attribution.

Bundled third-party media includes CC0 assets from Kenney and Freesound, plus the CC BY 4.0 score “Goliath” by Scott Buckley. The ejection cue uses the Kenney CC0 thruster sound; see the notices for per-file details and required attribution.

## Project documentation

- [Mission script](./docs/MISSION_SCRIPT.md)
- [Game design](./docs/GDD.md)
- [Art direction and asset provenance](./docs/ART_BIBLE.md)
- [Audio design and sources](./docs/AUDIO_DESIGN.md)
- [Test plan](./docs/TEST_PLAN.md)
