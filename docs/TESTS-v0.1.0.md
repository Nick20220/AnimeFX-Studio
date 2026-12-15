# AnimeFX Studio v0.1.0 verification

Tested December 14, 2026 (Pacific time) on Windows with Roblox Studio 0.751.0.7511587, Node.js 24.24.0 and Luau CLI 0.750. The test place was an unpublished Baseplate. No private game source or avatar assets are bundled.

## Results

| Effect | Studio runtime PC | Studio runtime Mobile | Installed designer PC | Installed designer Mobile |
| --- | --- | --- | --- | --- |
| Beam | Pass | Pass | Pass | Pass |
| Slash | Pass | Pass | Pass | Pass |
| Aura | Pass | Pass | Pass | Pass |
| Transform | Pass | Pass | Pass | Pass |
| Explosion | Pass | Pass | Pass | Pass |
| Shockwave | Pass | Pass | Pass | Pass |
| Particles | Pass | Pass | Pass | Pass |

- Built packages with Node. Luau compilation and the standalone [test suite](../tests/run.mjs) passed. Marker callback checks use a simulated signal.
- Installed the rebuilt designer in the Windows local Plugins folder. Studio identified it as a local plugin. Before adding the runtime to the place, exercised the actual designer buttons with two selected parts. Checked preview folders, generated effect and palette names, beam segments, particle rates and ring size in parts. Clear removed the preview. Used Azure on PC and Ember on Mobile.
- Loaded the runtime source from the rebuilt XML into ReplicatedStorage. Ran [Studio checks](../tests/Studio.client.luau) in Play mode. Both profiles passed instance, tracking, removal, expiry, budget and distance checks. Zero AnimeFX effect folders remained. The quick-start beam reached its second part and expired.
- The first demo run skipped effects when the spawn camera reset. Moved camera positioning before effect creation and after the default camera update. Recorded a new pass. Opened the generated gallery place separately in Studio and observed a matching live effect folder for every scene during playback.

## Scope and limitations

Mobile refers to the budget selected in desktop Studio. No physical-device frame times, multiplayer behavior or live animation-marker timing were measured. Studio logged an asset-type warning for ID 203785492 even in the control run with the test script disabled. AnimeFX does not reference that ID. A fresh operating system installation was not tested.

## SHA-256 of the two installable files

```text
99a0193f6507a5ced1550ff4a4d50015e60138b922415857f190d6bb4db1bb10  AnimeFX.rbxmx
af19d6a643c330bd7108300711c30b95e532a155ccf47631f84c8ff4741f65ab  AnimeFXStudio.rbxmx
```
