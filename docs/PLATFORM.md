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
