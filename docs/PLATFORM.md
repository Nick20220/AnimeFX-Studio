# Platform development

These branches extend v0.1.0. Rebuild with `node build.mjs`. The runtime remains a single ModuleScript. The two installable XML packages include the same runtime.

## Architecture audit at 01ce26a

The original runtime creates a new Heartbeat connection and instance tree per effect. A PC ring animates 36 individual parts. The limit counts handles, so a particle burst costs the same slot as an explosion. Beams have three co-moving ribbons. Only the initial distance is checked. The dock stores one selection snapshot, has no attack document and emits a fixed-coordinate string. Standalone doubles omit rotation and rendering. The existing public calls and seven kinds are regression targets.

## Renderer

Use `fx:play(kind, origin, target, palette, options)` in a LocalScript. The new kinds use the same cancellable lifetime as the originals.

- NovaBeam layers a jittered helical filament over three ribbons. Lightning makes a seeded, branching-width polyline. Both require distinct endpoints.
- Charge follows a part. Trail draws a swept blade arc with a native Trail. Debris uses a downward ray and temporary animated rocks and fissures. Supernova adds an expanding flash, particles and a ring. Nothing edits terrain or applies damage.
- Mesh takes a FileMesh ID in `asset` (a string like `rbxassetid://123`, replace with your own ID). Its default is a Studio sphere. Flipbook accepts a square sheet ID and `grid` 2, 4 or 8. Its fallback exercises the layout on a built-in particle texture. For a designed sequence import [Ripple.png](../assets/Ripple.png) as your own Roblox image and set grid 4. Regenerate it with `node tools/atlas.mjs`.
- Impact applies brief contrast and desaturation. Shake offsets the local camera. Use sparingly and omit for reduced motion. Sound plays a positional audio cue with `volume` 0–1. Supply an authorized sound ID or use the built-in impact. Preload your assets for timing-sensitive cues. Network loads can delay the audible start.
- Curve choices Linear, In, Out and Smooth remap normalized motion. Native particle, trail and audio clocks retain real time.

## Renderer verification

Windows Studio 0.751.0.7511587, unpublished Baseplate. [Rendering tests](../tests/Rendering.client.luau) passed all 11 new kinds on PC and Mobile profiles after the camera constructor fix and startup wait. Checked native objects, sound time advancing, camera displacement and handle cleanup. [Legacy tests](../tests/Studio.client.luau) passed both profiles. External uploaded mesh, image and audio permissions were not tested. No assets were uploaded.

## Timeline designer

Open Plugins → AnimeFX. Quick keeps the one-effect workflow. In Timeline, select a source part or model and optionally a second target. Otherwise the target is 24 studs forward. Choose Storm, Solar or Blade. Click a track to edit it. Click the kind, anchor or easing button to cycle. Each bar shows the start and duration in seconds. Edit numeric fields and leave the field to commit. Choose a color chip or enter six hex digits. Priority is 0–3. Use a numeric asset ID for custom media. Scroll down for budget and JSON.

Play runs once. Live repeats the sequence and restarts after edits. Stop cancels both active effects and pending cues. Undo and Redo apply to the document, with 60 retained edits. Export writes a snapshot into the JSON box. Select all and copy it before closing Studio. To import, paste a document there and press Import. Quick preview code and timeline documents have separate outputs.

In Studio 0.751.0.7511587 the installed plugin on an isolated Baseplate played Storm, switched presets, looped Solar, and stopped with zero active folders. Tested selecting, adding, cloning and removing layers, a hex chip, curve and anchor changes, Undo, Redo, Export and Import. Fixed narrow-dock wrapping and repeated the five-layer round trip (five played, none skipped). Confirmed Quick still creates a beam. Attack times are relative to playback start. A Sound and an effect sharing the same start time are dispatched in the same update.
