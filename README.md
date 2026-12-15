# AnimeFX Studio

A free, MIT-licensed Luau effects library and local Roblox Studio plugin.
Design a burst in Studio, copy its Luau call, then trigger it from a client script or animation marker.
The toolkit uses native beams, neon geometry and the default Roblox particle texture. No asset IDs, uploads, paid dependencies or network calls are required.

## Get started

- [Download v0.1.0](https://github.com/Nick20220/AnimeFX-Studio/releases/tag/v0.1.0) or [read the Studio test results](docs/TESTS-v0.1.0.md)
- [Watch the seven-effect demo](https://github.com/Nick20220/AnimeFX-Studio/releases/download/v0.1.0/AnimeFX-v0.1.0.mp4) or [download the gallery place](https://github.com/Nick20220/AnimeFX-Studio/releases/download/v0.1.0/AnimeFXGallery.rbxlx). Open the place in Studio and press Play. The [gallery script](examples/Gallery.client.luau) controls the camera while it loops.
- [Energy beam quick-start](docs/QUICKSTART.md)
- [AI coding assistant guide](docs/AI_GUIDE.md)
- [Contributing](CONTRIBUTING.md) and [changelog](CHANGELOG.md)
- [Release checklist](docs/RELEASE.md)

Early preview: physical mobile benchmarks and real animation-marker timing are not yet verified.

## Install in a blank place

1. Download the repository ZIP and extract it. In Studio, right-click **ReplicatedStorage** in Explorer and use **Insert from File** to load [AnimeFX.rbxmx](dist/AnimeFX.rbxmx). Alternatively create a ModuleScript named **AnimeFX** there and paste [the module](src/AnimeFX.luau).
2. Add a LocalScript in **StarterPlayer → StarterPlayerScripts** and paste [Showcase](examples/Showcase.client.luau). Press **Play** and face an open area. Seven effects run once over about nine seconds.
3. Remove the showcase when you integrate your own effects. Keep one shared engine per client so all attacks share a budget.

## Optional Studio designer

On Windows, copy the release file `AnimeFXStudio.rbxmx` into `%LOCALAPPDATA%\Roblox\Plugins` and open a new Studio session. Use **Plugins → AnimeFX**. Install only one copy. The following Studio workflow is an alternative.

In edit mode, insert [AnimeFXStudio.rbxmx](dist/AnimeFXStudio.rbxmx) into **ServerStorage**. The resulting Script should contain an AnimeFX ModuleScript. Right-click the parent Script and choose **Save as Local Plugin**. Keep its child attached. Remove the temporary Script from ServerStorage after installation. Restart Studio if the AnimeFX toolbar is missing.

Open **Plugins → AnimeFX**, select a part or model in Workspace, and click the effect, palette and budget buttons to cycle through options. Enter three space-separated numbers for scale, seconds and particle count. Click **Preview selection**. For Beam, select a second object or use the default endpoint 24 studs forward. Clear the preview or close the panel to stop it.

Copy the generated call from the text box into a LocalScript after defining `fx` as below. The call captures world coordinates. Replace the frame with a live character part for a following aura. Changing the selection, effect, palette, budget or numbers clears the previous snippet and preview. Preview again after moving an object. The plugin contains its own module copy and does not install the runtime into your game.

## First effect

```lua
local FX = require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
local fx = FX.new()
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

FX.define("Solar", {color = Color3.fromRGB(255, 190, 45), count = 48})
fx:play("Aura", root, nil, "Solar", {duration = 3})
local start = root.CFrame * CFrame.new(0, 0, -2)
fx:play("Beam", start, start.Position + start.LookVector * 25, "Solar")
script.Destroying:Connect(function() fx:destroy() end)
```

## Runtime API

`FX.new(profile?)` creates a controller. Omitting the profile chooses Mobile on touch devices without a keyboard and PC elsewhere. Pass `"Mobile"` or `"PC"` explicitly for hybrid devices or user preferences.

| Profile | Concurrent effects | Camera range (studs) | Particle multiplier | Ring segments |
| --- | ---: | ---: | ---: | ---: |
| Mobile | 10 | 150 | 0.4 | 16 |
| PC | 32 | 350 | 1 | 36 |

`fx:play(kind, at, target?, preset?, options?)` accepts a Vector3, CFrame or BasePart as the origin. Only Beam requires a target, a distinct world-space Vector3. Pass nil to skip a positional argument. The result is a handle with an idempotent `handle:stop()`. A skipped effect returns nil and either `"budget"` or `"distance"`. Invalid inputs raise errors. Distance is sampled at spawn, using the nearest point on the segment for beams.

| Kind | Visual and placement |
| --- | --- |
| Beam | Three layered ribbons and endpoint sparks. Endpoints stay fixed. |
| Slash | Curved, tapered arc sweeping forward along local negative Z. |
| Aura | Rising particles follow a supplied BasePart until expiry or removal. |
| Transform | Flash and ring at the initial position with a following aura. |
| Explosion | Expanding flash, radial debris sparks and a ring. |
| Shockwave | Hollow ring in the origin’s local XZ plane. Place slightly above the floor. |
| Particles | One omnidirectional burst. |

`FX.define(name, options)` registers a unique preset in the current module instance. Built-ins are Azure (default), Ember and Orchid. New presets inherit Azure. Per-call overrides leave the preset intact.

| Option | Valid values | Azure |
| --- | --- | --- |
| color | Color3 | RGB 36, 178, 255 |
| size | 0.1–8 | 1 |
| duration | 0.1–30 seconds | 0.55 |
| count | Integer 1–120, burst count and aura rate before scaling | 36 |

`fx:count()` returns live effects. `fx:clear()` stops visuals while retaining bindings. `fx:destroy()` also disconnects all markers and retires the controller.

### Animation markers

Add an event named **Strike** to your own animation. Obtain an AnimationTrack from your Animator and bind before playback. See [Attack](examples/Attack.luau) for a standalone example.

```lua
local unbind = fx:bind(track, "Strike", function(parameter)
    fx:play("Slash", root.CFrame * CFrame.new(0, 0, -2), nil, "Orchid")
end)
track.Ended:Once(unbind)
track:Play()
```

Callbacks receive the marker parameter. For looping tracks, disconnect when unequipping. Keep damage and hit validation on the server. Client effects are cosmetic and visible locally. For multiplayer, send validated attack data to observing clients and render locally.

### Performance and testing

Profile dense battles on target devices. The limits above are static defaults. A ring updates one part per segment every frame. Use fewer overlapping rings or a Mobile controller on slower devices. Count has no effect on Slash or Shockwave.

With Node.js 18+ and the free [Luau CLI](https://github.com/luau-lang/luau/releases) on PATH, run from the repository root.

```sh
node build.mjs
luau-compile --null src examples tests
node tests/run.mjs
```

Set the LUAU environment variable to an executable path if needed. The runner uses doubles to check constructors, budgets, culling, marker dispatch and cleanup. It does not emulate Roblox rendering, transforms or property validation.

For engine checks, install the runtime and paste [Studio smoke tests](tests/Studio.client.luau) into a LocalScript in StarterPlayerScripts in a clean baseplate. Run Play without the showcase. Watch Output for `AnimeFX Studio smoke tests passed`. Both profiles run on the current client. The test checks all seven effects, segment counts, particle rates, collision flags, expiration, moving and detached models, concurrency limits and distance culling. Physical device performance still requires separate measurements.

For a designer regression check, select two parts and preview Beam. Switch to Slash and verify the beam and its generated call disappear. Preview again and check the new call says Slash. Enter invalid parameters, then change selections and close the dock. Verify no old snippet or active preview remains. Test marker timing with an animation you own.

### Contributing

Edit files under src, rebuild both XML packages and include regression tests. The build also generates a disposable gallery place in dist from the module and example script. Keep contributions original or compatible with the [MIT license](LICENSE). Do not commit place files or credentials.

Roblox references include [beams](https://create.roblox.com/docs/effects/beams), [particle emitters](https://create.roblox.com/docs/effects/particle-emitters), [animation events](https://create.roblox.com/docs/animation/events) and [Studio plugins](https://create.roblox.com/docs/studio/plugins).
