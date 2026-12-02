# Runtime observations

These are behaviors that named people saw on a specific runtime. None of them is part of an API contract.

**Rules for agents:**

- Never turn an observation into a production rule or a layout constant.
- Each entry ends with a test. Run that test on the runtime you are targeting, and report the result.

## O1. Pane size classes inside ArrangementView

- **Source:** [Sarunw](https://sarunw.com/posts/arrangementview-inner-size-classes/), corroborated by Chad Etzel.
- **Observed:**
  - Inside a pane, the split axis becomes compact. Side by side, the pane's width is compact. Stacked, its height is compact.
  - On iOS 27.1, the view passed directly as the primary or secondary reads the **window's** size classes, while its nested children read the **pane's**.
  - On iOS 27.2 the two agree.
- **Apple:** the documentation says nothing about per-pane size classes, and Apple has not confirmed either the iOS 27.1 behavior or a fix.
- **Mitigation:** wrap each pane's content in a `VStack { }`, or read the window's traits outside the arrangement and pass them in.
- **Test:**
  1. Put a size-class reader on the top-level pane view, and another on a nested child.
  2. Run on the 27.1 and 27.2 runtimes, both side by side and stacked.
  3. **Fail** if the two readers disagree on 27.2, or if a narrow pane picks the wide layout without that being intended.

## O2. "Half Duo" from a stale SDK stamp

- **Source:** [Blake Crosley](https://blakecrosley.com/blog/prepare-your-app-for-iphone-duo).
- **Observed:** a binary stamped with SDK 27.0 got no vertical bars and empty reserved-region queries, and left about 80 pt short of the trailing edge.
- **Apple:** consistent with the SDK tiers on the prepare page.
- **Test:** run `scripts/inspect-sdk-stamp.sh` on the built `.app` before you debug any layout.

## O3. Limits of the vertical bar controls

- **Source:** [DevelopersIO, Yutaka Inoue](https://dev.classmethod.jp/en/articles/ios27-1-iphone-duo-vertical-bar/).
- **Observed:**
  - You can't force the vertical bar on, and you can't choose its edge.
  - Text-only items marked `.verticalPreferred` overflow the bar.
  - The default compression keeps the tab bar.
- **Apple:** consistent with the documentation, which offers only `automatic` and `disabled` behaviors and a read-only edge.
- **Test:** in the simulator, check each screen's bar with the outer display in landscape and with the keyboard showing.

## O4. Simulator window sizes [MEASURE]

- **Source:** Sarunw and Blake Crosley, on the iOS 27.1 and 27.2 simulators. Their results agree.

| Pose | About (pt) |
|---|---|
| Closed, portrait | 466 × 678 |
| Closed, landscape | 678 × 466 |
| Open, portrait | 669 × 951 |
| Open, landscape | 951 × 669 |

- **Other measurements:**
  - vertical bar column: about 84 pt (Expo measured the same)
  - fold band, when queried with inactive regions: about 40 pt
  - outer camera occlusion: about 37 × 37 pt
  - left pane in Split View: about 469 pt (Expo)
- **Use:** only as a reference when checking screenshots in QA. Never in code.

## O5. Bugs seen during a real migration

- **Source:** Blake Crosley.
- **Observed:**
  1. A sheet with a text-only "Done" button reserved an empty vertical bar.
  2. Full-bleed media sat under the outer camera.
  3. Inner portrait stacked a split that assumed side by side.
  4. A card opened mid-fold was stretched into the compact layout.
  5. A grid with even columns, centered on its content rather than on the fold, still crossed the fold.
  6. A regular-width layout written "for the Duo" broke on a large classic iPhone in landscape.
- **Test:** add each one to the Step 9 matrix in `testing-matrix.md`.

## O6. The simulator differs from the device

- **Source:** SwiftLee; Expo, citing the Xcode 27.1 release notes.
- **Observed:** StandBy and most app extensions are unavailable in the Duo simulator runtime. Cameras and reachability also differ from the device.
- **Test:** run the critical flows on a physical device before you call the app optimized.
