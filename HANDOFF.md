# AnimeFX Studio — Handoff (2026-12-14)

Codex hit its usage limit mid-phase. This file records the exact state so work can resume. Nothing was rewritten, merged or deleted while preserving it.

## Branch map

| Branch | Tip | Content | Status |
|---|---|---|---|
| `main` (tag `v0.1.0`) | `01ce26a` | v0.1.0 release | Released, untouched |
| `docs/v0.1.0-release` (remote only) | `9b40714` | Release docs branch | Untouched |
| `platform/01-rendering` | `0ce97ea` | Phase 1: procedural renderer | Complete, Studio-verified |
| `platform/02-editor` | `18c0174` | Phase 2: layered attacks + timeline editor | Complete, Studio-verified |
| `platform/03-config` | WIP commit on top of `18c0174` | Phase 3: attack JSON schema / validation | **In progress** |

Branches stack linearly: `main → 01-rendering → 02-editor → 03-config`. Merge none of them into `main` until phase 3 is finished and reviewed.

## Completed features

- **v0.1.0 (main):** seven effects (Beam, Slash, Aura, Transform, Explosion, Shockwave, Particles), a Studio designer plugin, palettes, PC/Mobile budgets, animation-marker bindings, culling, lifecycle cleanup and a seven-scene gallery. See `CHANGELOG.md`.
- **Phase 1 (`platform/01-rendering`):** 11 new kinds: NovaBeam, Lightning, Charge, Trail, Debris, Supernova, Mesh, Flipbook, Impact, Shake and Sound, plus easing curves. See `docs/PLATFORM.md`, "Renderer".
- **Phase 2 (`platform/02-editor`):** `fx:attack()` layered scheduling and a Timeline mode in the plugin: tracks, Live loop, Undo/Redo (60 edits) and JSON Export/Import. See `docs/PLATFORM.md`, "Timeline designer".

## Current phase: 3, attack config documents (`platform/03-config`, WIP)

Partly done (uncommitted when Codex stopped; saved as the WIP commit):

- `schema/attack-v1.json` (new): JSON Schema 2020-12 for an attack document (`version` = 1, `name`, 1–32 `layers`).
- `tools/validate.mjs` (new): standalone Node validator for that schema. Usage: `node tools/validate.mjs file.json ...`
- `examples/ion-cascade.json`, `examples/violet-arc.json` (new): sample attack documents.
- `src/AnimeFX.luau`:
  - layer `asset` must match `rbxassetid://<digits>` (33 characters or fewer);
  - layer `preset` must be Azure, Orchid or Ember;
  - `FX.decode` rejects literal `null` outside quoted strings, because JSONDecode silently drops null members.
- `tests/checks.luau`: added validation-rejection cases and immutable-scheduling/cancellation checks.
- `tests/mock.luau`: added `Color3.fromHex` to the mock.
- `tests/Documents.client.luau` (new): Studio client test that round-trips both example documents through decode/encode/attack, rejects six malformed inputs, and tests pending-attack cancellation. **The file may be incomplete**: it ends after `task.wait(.4)` with no final assertion or PASS print.
- `dist/AnimeFX.rbxmx`, `dist/AnimeFXStudio.rbxmx`: rebuilt after the source change (timestamps are later than `src`).

## Unfinished tasks

1. Finish `tests/Documents.client.luau`: assert `pending.played==0`, then print a PASS line.
2. Check that `schema/attack-v1.json`, `tools/validate.mjs` and `FX.validate` in `src/AnimeFX.luau` enforce the same rules. Cover kinds, field ranges, the 32 KiB limit, presets and asset patterns.
3. Add a "Config documents" section to `docs/PLATFORM.md` covering the schema, the validator CLI and the null rule.
4. Add the phase 1–3 entries to `CHANGELOG.md`.
5. Run the tests below, then decide on merging or opening a PR into `main`.

## Modified files (WIP commit)

Modified: `src/AnimeFX.luau`, `tests/checks.luau`, `tests/mock.luau`, `dist/AnimeFX.rbxmx`, `dist/AnimeFXStudio.rbxmx`
New: `schema/attack-v1.json`, `tools/validate.mjs`, `examples/ion-cascade.json`, `examples/violet-arc.json`, `tests/Documents.client.luau`, `HANDOFF.md`
Not committed (ignored by `*.rbxlx`): `dist/AnimeFXGallery.rbxlx`, which was rebuilt locally. A copy is in the local backup.

## Known bugs / risks

- `tests/Documents.client.luau` looks cut off (see above).
- The `null` check in `FX.decode` is a lexical heuristic. Check escaped-quote edge cases, for example a string ending in `\\"`.
- Layer `preset` now only allows Azure, Orchid and Ember. Confirm the Timeline designer's preset buttons (Storm, Solar, Blade) are document-level themes and are never written into layer `preset`. If they are, export → import breaks.
- Inherited from v0.1.0: physical mobile performance and real animation-marker timing are still unmeasured. Uploaded mesh, image and audio permissions were never tested.

## Tests

Verified (by Codex, Studio 0.751.0.7511587, before this handoff):
- `tests/Rendering.client.luau`: all 11 new kinds, PC and Mobile.
- `tests/Studio.client.luau`: legacy regression, both profiles.
- Timeline designer manual pass, including the five-layer Export/Import round trip.

**Not verified (phase 3 WIP was never run):**
- `tests/checks.luau` new sections (standalone Luau with `tests/mock.luau`).
- `tests/Documents.client.luau` in Studio.
- `node tools/validate.mjs examples/*.json`.
- `node build.mjs` output consistency. The dist files appear rebuilt, but this is unconfirmed.

Node and Luau/Lune are not installed on this PC. The Studio tests above were not repeated during this handoff.

## Exact next steps for Codex

1. `git fetch origin`, `git checkout platform/03-config`, then `git log -3` to confirm the WIP commit is the tip.
2. Finish `tests/Documents.client.luau` (Unfinished task 1).
3. Run `node tools/validate.mjs examples/ion-cascade.json examples/violet-arc.json` and the standalone `tests/checks.luau`. Fix any mismatches (task 2).
4. `node build.mjs` to rebuild `dist/`.
5. Run **only** `tests/Documents.client.luau` in Studio. Phases 1–2 are already verified, so don't repeat their Studio runs unless the runtime changes again.
6. Update `docs/PLATFORM.md` and `CHANGELOG.md` (tasks 3–4), then replace the WIP commit message with a normal commit on top. Don't rewrite pushed history.
7. Open PRs in stack order: `01-rendering` → `main`, then `02-editor`, then `03-config`. Don't merge until review.

## Safety notes

- Full local backup: `../AnimeFX-Studio-backup-20261214-212847/` and `../AnimeFX-Studio-backup-20261214-212847.zip` (includes `.git`).
- No credentials were found in the changes. `.gitignore` excludes `.env*`, `*.pem`, `*.key` and place files.
- MultiverseZ was not touched.
