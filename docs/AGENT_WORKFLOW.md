# Token- and request-efficient Copilot workflow
## Objective
Minimize total cost of completed, verified milestones, not raw prompt length. No claim of measured token savings. Copilot billing depends on plan/model/features; check account usage and current rates instead of assuming fixed token/request pricing.

## One agent first
Use VS Code Copilot agent with project instructions. Do not build a multi-agent orchestrator, custom agent zoo or RAG system at M0. Use built-in planning only for cross-system changes; for trivial changes, request a short plan inline.

## Research before implementation
- Before substantial engine, gameplay, architecture, rendering, input, or performance work, check current Godot 4.8 documentation and the relevant installed skill references.
- Prefer version-matched official Godot documentation for APIs and constraints. Use reputable production/postmortem sources for broader design practice, and distinguish advice from verified engine behavior.
- Search narrowly for the exact problem; do not browse broadly or repeat research when the project already has a verified pattern.
- Reuse an existing project pattern or documented engine capability when it fits. Add abstractions only when a real repeated need is demonstrated.
- Record the chosen approach and relevant source links in the implementation handoff when the research materially affects the design.

## Session protocol
1. Build in consolidated increments: M3-M5 vertical-slice maturity, M4-M6 presentation maturity, or M7 only for the final platform gate.
2. Do not return for human review after each 60-90 second mechanical change or implementation substep.
3. Ask for human review at meaningful gameplay, visual, or release gates:
   - A first complete playable descent with understandable controls and a clear outcome.
   - A performance-tested build with real device evidence.
   - A presentation-complete build with original/licensed assets and release packaging.
4. Inside each increment, use existing engine APIs and reference-quality skill patterns; add tests and deterministic behavior as part of the implementation.
5. Human value is concentrated on pacing, readability, cinematic impact, art direction, and acceptance. Mechanical implementation and ordinary debugging remain AI-owned.
6. Agent checks PROJECT_STATE and DECISIONS, inspects only relevant code/spec.
7. Implement the coherent diff. Run targeted tests and startup checks.
8. Report changed files, tests actually run, known gaps, and the next human decision only.
9. Approved checkpoints may be committed or pushed only after explicit confirmation.
10. Update PROJECT_STATE with verified status, next action and blockers.

## Engineering references
- [Godot 4.8 scene organization](https://docs.godotengine.org/en/4.8/tutorials/best_practices/scene_organization.html): keep scenes self-contained, responsibilities clear, and avoid speculative architecture.
- [Godot 4.8 project organization](https://docs.godotengine.org/en/4.8/tutorials/best_practices/project_organization.html): organize scene-related assets near their owning scene.
- [Godot 4.8 Resources](https://docs.godotengine.org/en/4.8/tutorials/scripting/resources.html): use Resources for reusable authored data, not for runtime behavior that belongs to nodes.
- [Godot 4.8 controller and gamepad input](https://docs.godotengine.org/en/4.8/tutorials/inputs/controllers_gamepads_joysticks.html): use named actions and shared keyboard/controller paths.
- [Godot 4.8 physics interpolation](https://docs.godotengine.org/en/4.8/tutorials/physics/interpolation/using_physics_interpolation.html): update interpolated transforms on physics ticks and reset interpolation after teleports.
- [Godot 4.8 CPU optimization](https://docs.godotengine.org/en/4.8/tutorials/performance/cpu_optimization.html): profile representative gameplay and optimize measured bottlenecks.
- [Godot 4.8 3D performance](https://docs.godotengine.org/en/4.8/tutorials/performance/optimizing_3d_performance.html): choose rendering and scene techniques against measured target hardware.
- [Vertical slice practice](https://github.com/adventuresincausality/game-development-constitution/blob/main/content/principles/GDC-L1-PROD-0003.md): distinguish a cheap prototype that tests whether an idea works from a connected slice that tests whether the production workflow reaches the intended quality. Apply selectively; do not over-polish the slice instead of progressing.

## Anti-waste rules
- Never ask agent to regenerate all documentation or restate the whole project.
- No simultaneous competing agents editing same files.
- Use exact errors/log excerpts and paths when debugging.
- After two failed repair attempts, stop, summarize evidence and seek a new diagnosis instead of looping.
- Prefer deterministic scripts/tests over conversational inspection.
- Reuse existing assets, components and patterns; don't scaffold future milestones.
- Record real Copilot usage per milestone if available, but don't invent token figures.

## Model routing policy
Choose lower-cost eligible model for mechanical edits, tests and routine refactors; stronger reasoning model for architecture, unfamiliar engine issues or persistent failures. Verify current availability and request multiplier in your own plan before selecting. Model choice is not hardcoded.

## Human review checklist
Does the scene run? Does it feel right? Did input matter? Are tests evidenced? Any unapproved scope change? Are source/license notes clean? Approve or reject with one actionable reason.
