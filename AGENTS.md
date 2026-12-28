# IRONFALL agent operating contract
Product: original cinematic interactive orbital descent; Godot 4.x, GDScript, third-person, Mobile renderer baseline, offline-first, desktop-first prototype, eventual mobile support. Exact engine patch must be verified before pinning. Human approval is required for changing product decisions, assets/accounts/repository remotes, and milestone acceptance.

For any game-development task, load the `router` skill first and follow the skill it points to.

## Context discipline
- First inspect git status, docs/PROJECT_STATE.md and docs/DECISIONS.md.
- Read ONLY the task-relevant spec and files. Do not recursively dump the repo or load all docs.
- One coherent task per session; specify scope and acceptance tests.
- If requirements conflict, report conflict briefly; do not guess or silently broaden scope.
- Prefer existing built-in Godot functionality; no new dependency without approval.
- Avoid custom multi-agent frameworks, background agents and speculative abstractions.
- Keep response concise: outcome, changed files, tests with actual results, risks, next gate. No repeated spec summaries.
- Before editing: state plan (max 5 bullets) and wait for approval if scope, architecture or assets change. For approved milestone tasks, implement without repeated confirmations within agreed scope.
- After editing: validate syntax/import, run targeted tests and headless launch where possible, inspect diff; never fabricate tests.
- Update PROJECT_STATE.md with only factual progress; update DECISIONS.md only for approved decisions.
- Do not commit/push, delete files, install plugins, change external services or spend money without explicit owner approval.

## Engineering
Typed GDScript for core logic. Separate cinematic timeline, player input, camera, suit state and visual effects. Fixed physics step for movement. Swept collision safeguards for high-speed hazards. Deterministic seeded events where useful. Data-driven tuning. No backend, telemetry or networking. Placeholder assets first. Original/licensed content only.

## Creative priority
Cinematic readability > spectacle > control depth > scoring. Never replace meaningful control with an unskippable cutscene; ensure first-run and replay pacing differ appropriately.
