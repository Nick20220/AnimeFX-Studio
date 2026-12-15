# Release checklist template for v0.1.0

See the [test report](TESTS-v0.1.0.md) for observed results and the [release page](https://github.com/Nick20220/AnimeFX-Studio/releases/tag/v0.1.0) for published files. This template lists steps to repeat when preparing a build.

- [ ] Review and merge release documentation.
- [ ] Rebuild packages and rerun compilation and automated tests from the release commit.
- [ ] Repeat blank-place runtime and standalone plugin smoke tests; record Studio version and results.
- [ ] Check installation instructions on a clean setup.
- [ ] Publish a short original demo and disclose untested physical mobile performance and real animation-marker timing.
- [ ] Create a GitHub release tagged v0.1.0 with `dist/AnimeFX.rbxmx` and `dist/AnimeFXStudio.rbxmx` attached.

Suggested release notes: Initial preview of AnimeFX Studio, an MIT-licensed Roblox VFX runtime and local designer with seven effects, customizable presets and PC/Mobile budgets. See the README for installation and limitations. Effects are cosmetic; server-side damage is not included.

No physical-device benchmark is claimed. Report measured frame times with device, Studio/client version, effect counts and test conditions before making performance claims.
