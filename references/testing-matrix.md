# Testing matrix

## Tools

| Tool | Use |
|---|---|
| Device Hub iPhone Duo simulator (Xcode 27.1 or later) | Pose buttons under the bezel: Closed, Partially Open, Open. Hold Option and drag the slider to set any hinge angle. Rotate left and right. |
| Resizable iPhone simulator (Device Hub) | Checks sizes along a continuum, without tying the test to a Duo pose. |
| iPhone Mirroring (macOS 27) | Resize the app to extreme sizes on real hardware. |
| Split View in the simulator | Drag the app by its home indicator to one side, then to the other side. |
| Physical iPhone Duo | Cameras, reachability, StandBy, extensions, and the final sign-off. |

**Automation.** As of 2 December 2026, the Apple documentation I reviewed has no public API for setting the pose or hinge angle from UI tests, `devicectl` or `simctl`. Plan the pose passes as manual QA. To keep that manual work small:

- Put layout math in pure functions, and unit-test them. `examples/PaneGeometryTests.swift` is an example.
- Snapshot views with `horizontalSizeClass` and `verticalSizeClass` trait overrides, covering every combination in the size-class table.

## Per-screen matrix

Check every item for every main screen.

- [ ] Outer display, portrait
- [ ] Outer display, landscape
- [ ] Inner display, portrait
- [ ] Inner display, landscape
- [ ] Partially open like a book
- [ ] Partially open like a tent, or standing on its edge
- [ ] Split View with the app on the **left**
- [ ] Split View with the app on the **right** (the vertical bar moves to the other side)
- [ ] Fold and unfold mid-task: scroll position, focus, any open sheet, and playback all survive
- [ ] Inner camera in use (FaceTime or a camera app): the occlusion is avoided
- [ ] Keyboard showing: toolbar items overflow in the order you set
- [ ] Largest Dynamic Type size
- [ ] Reduce Transparency, which gives the vertical bar a background
- [ ] Right-to-left locale: the vertical bar stays on the camera's physical edge
- [ ] A large non-Duo iPhone in landscape, and an iPad: no regressions
- [ ] Each item in `runtime-observations.md` O5 checked
- [ ] Pane size-class test (O1) run on the 27.1 and 27.2 runtimes

## Gate report

Report every item with one of these results:

| Result | Meaning |
|---|---|
| **pass** | The check passed. |
| **fail** | Give the defect and the screen. |
| **not run** | Give the reason. |
| **simulator only** | Still needs a device check. |

Never report a check as passed when it only ran in the simulator but needs a device.
