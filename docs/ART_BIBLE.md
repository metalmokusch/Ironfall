# Art Bible v1.1
Original epic, monumental military science fiction: war in orbit, immense deployment formations, and one vulnerable operator dwarfed by industrial scale. The setting, characters, armor, insignia, terminology, framing, and event staging are original and unaffiliated with existing franchises.

Keep the target planet visible from the opening drop and make its apparent size grow through the approach. Ejection traffic uses distant, subdued armored capsule silhouettes; keep the allied squad readable around the operator and give ships continuous, separated flight paths.

Heavy engineered silhouettes, exposed joints and actuators, institutional brutalism, physical controls, and restrained CRT-like instrumentation. Bring in cyberpunk through worn analog-digital interfaces, signal interference, hacked/field-repaired systems, and dense utilitarian detail, not generic neon city styling. Keep spectacle readable: clear operator silhouette, planet scale, formation depth, controlled contrast, and unambiguous hazard cues.

## Player suit
Design the operator as a powered military combat suit, not a generic civilian/EVA astronaut. Build a distinct silhouette, proportions, panel layout, helmet, markings, palette, and mechanisms around an armored, mobility-supporting pressure system. Favor a compact human-readable outline, articulated hard protection over a sealed flexible under-suit, visible load-bearing joints/actuators, and integrated life-support hardware. It should feel heavy and formidable at rest but permit readable agile movement; avoid a spherical bubble helmet or recognizable third-party insignia.

Palette references: void #111820; steel #243A45; cyan #00D4D8 navigation; amber #E5A33B warning; plasma #E34C32 danger; armor #C5C9C4. Layered planet/atmosphere, immense near/mid/far formations, and heavy industrial scale. Camera shake should feel physical but remain reduced-motion-aware and never obscure hazards; the first-person view sits at the helmet and reflects suit lean/roll. Tactical HUD graphics use world-tracking brackets, edge guidance, and labeled range/course marks rather than floating gate props; the final assault deck uses restrained blue/amber approach lighting. Use freely available assets as fidelity multipliers, then integrate them to this art direction. Track original/license provenance for each final asset and verify AI-generated assets before use.

## Free asset sourcing
Use free assets to raise fidelity without letting mixed packs dilute the art direction. Keep one primary modular kit for each environment, normalize scale and material response, and re-author colors, lighting, decals, silhouette, and wear to this Bible. Use imported hero assets only after checking close-up readability, animation/rig suitability, texture cost, and renderer compatibility. Favor GLB/glTF for Godot scene imports.

## Integrated in the playable slice

- **Kenney Space Station Kit 1.0** ([source](https://kenney.nl/assets/space-station-kit), creator Kenney, CC0; exact included terms: `assets/kenney_space_station/License.txt`). The five selected GLBs (`floor`, `wall-window`, `structure-panel`, `pipe`, `rocks`) and the shared `Textures/colormap.png` form the launch-chamber modules and debris dressing. Godot GLB import settings retain the default root scale; in-scene materials are overridden to the IRONFALL steel/rock palette. The selection is intentionally small; it is set dressing, not a finished production environment.
  - `floor.glb` — SHA-256 `bf61eafc5c4159e1103d88a2973664f55b9e1531a0b3451d90b42d3387132449`
  - `wall-window.glb` — SHA-256 `55053731040bad9e0a02cd5cbef4d6ce4516f40019d41488eb36a5bdebcda6f3`
  - `structure-panel.glb` — SHA-256 `4544540913ac40e9a4363b8866a926e8a57d48cbadf92020491f20aa7817f641`
  - `pipe.glb` — SHA-256 `b33fe37fee9d1dfe92dc75d5af7e54877199b9d865cb988afa25f40b7bed49ef`
  - `rocks.glb` — SHA-256 `cdad530e15972f1f3cdf4dec1d1ca2d3b9406b46c2bbd67bb67abf3bbf173aa3`
  - `Textures/colormap.png` — SHA-256 `6ca023be9f12e8c2358fcf94320c8a894b4c05a3dd0bad1f5c268312053caca1`

### Runtime procedural detailing

`main.gd` generates FastNoiseLite color and normal textures at runtime for armor, station modules, and wreckage. Eight encounter silhouettes (carrier, interceptor, fractured rock, drive core, cargo spill, hull plates, reactor cage, and dropship) are original procedural geometry rather than a repeated warning gate. These materials and meshes have no external asset source or license; visual quality and mobile performance still need playtesting.

### Additional curated candidates (not yet downloaded or approved for inclusion)
- [Quaternius Modular Sci-Fi MegaKit](https://quaternius.com/packs/modularscifimegakit.html): 277 modular environment models, glTF/FBX/OBJ/Blend, CC0. Strongest candidate for chamber/ship architecture. The site distinguishes the free subset from paid complete/engine-integrated versions; only use files actually obtained from the free download.
- [Quaternius Sci-Fi Essentials Kit](https://quaternius.com/packs/scifiessentialskit): 65 futuristic props/animated models, glTF and CC0. Candidate for background machinery and selected props, not a default hero-suit choice; its stylized robots/guns need a visual-fit test.
- [Poly Haven models and materials](https://polyhaven.com/) / [license](https://polyhaven.com/license): human-made 3D models, PBR textures and HDRIs under CC0. Best as selective realistic surface/material/environment support, not as a second competing geometry style.
- [ambientCG](https://ambientcg.com/) / [license](https://docs.ambientcg.com/license/): CC0 PBR materials, HDRIs and models. Use a restrained subset to bring coherent steel, painted armor and worn industrial surfaces to modular geometry.
- [NASA Advanced Crew Escape Suit 3D model](https://science.nasa.gov/3d-resources/advanced-crew-escape-suit/): downloadable GLB useful as a technical silhouette/reference study. NASA's media terms are not a blanket game-asset license and restrict endorsement/identity use; do not ship this model or NASA identifiers without a specific rights review. Create an original suit from the mechanical cues instead.

### Style integration gate
The selected Kenney modules have been imported and re-materialized, but their final visual fit, asset budget, and performance on the named hardware still require visual and device validation. Reject packs that force a low-poly/toy look, introduce recognizable third-party branding, obscure the operator or hazard, require unapproved paid tiers, or exceed the measured asset/performance budget. Keep a provenance record per shipped asset: asset name, source URL, creator, exact license/version, file/version or hash, modifications, attribution (if any), and import settings.
