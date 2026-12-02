# iPhone Duo Optimization Skill

An agent skill that takes an existing production iOS app (SwiftUI, UIKit or mixed) through optimizing for the foldable iPhone Duo. It works one step and one pull request at a time, and each step has a gate that must pass before the next one starts.

The skill covers:

- the iOS 27.1 SDK switch, which puts system bars in a vertical strip
- fold-aware layouts with `ArrangementView`
- `ReservedRegion` for the fold and the cameras
- an audit of scrolling content that can cross the fold
- hinge input
- a verification checklist covering every device pose
- App Store screenshot requirements

Every API in the skill was checked against Apple's documentation and the installed SDK, as of December 2026. Each claim is tagged by its source: **[DOC]**, **[SDK]**, **[TALK]**, **[FORUM]**, **[COMMUNITY-RUNTIME]**, **[MEASURE]** or **[RECOMMENDATION]**.

The skill works through seven stages, in order: discover, audit, classify, plan, implement, verify, report. It produces a findings report before it changes any code, and it asks before making product decisions or changing the SDK.

## Contents

```
iphone-duo-optimization/
├── SKILL.md                            # agent entry point: rules, workflow, approvals, gates
├── references/
│   ├── production-guide.md             # the full step-by-step guide
│   ├── api-availability.md             # each symbol's framework, minimum iOS, how it was verified
│   ├── runtime-observations.md         # community-reported behavior, each with a test
│   └── testing-matrix.md               # device poses to test, tools, gate report format
├── scripts/                            # read-only helpers
│   ├── inspect-build-configuration.sh  # SDK, deployment target, Info.plist keys
│   ├── inspect-sdk-stamp.sh            # SDK version stamped into a built .app
│   ├── check-duo-symbols.sh            # asks the installed SDK which iPhone Duo APIs exist, from which iOS version
│   ├── duo-symbols-probe.swift         # probe file used by check-duo-symbols.sh
│   └── audit-layout-assumptions.sh     # finds device, screen, orientation and idiom assumptions
└── examples/                           # Swift samples that type-check against the iOS 27.2 SDK
    ├── ArrangementExamples.swift
    ├── FoldAwareGrid.swift
    ├── ReservedRegionExamples.swift
    ├── ToolbarExamples.swift
    ├── HingeAndCameraExamples.swift
    ├── PaneGeometry.swift              # pure layout math
    └── PaneGeometryTests.swift         # Swift Testing; 8 tests pass
```

## Verification status

- **Examples:** type-checked with Swift 6 against the Xcode 27.2 / iOS 27.2 simulator SDK, at deployment targets 27.1 and 18.0. They produced no errors and no warnings. They have not been run on a device.
- **Pane geometry tests:** all 8 pass with `swift test` on macOS.
- **Scripts:** run against real Xcode projects.
- **Not yet verified:** the runtime behavior of the SwiftUI layout examples in every device pose.

## Install

Copy the `iphone-duo-optimization` folder into your agent's skills directory:

| Agent | Location |
|---|---|
| Claude Code (personal) | `~/.claude/skills/iphone-duo-optimization/` |
| Claude Code (one project) | `<repo>/.claude/skills/iphone-duo-optimization/` |
| Other agents that support `SKILL.md` | that agent's skills folder |

Then ask the agent something like:

> optimize this app for iPhone Duo

## Requirements

- Xcode 27.1 or later, which includes the iOS 27.1 SDK and the iPhone Duo simulator in Device Hub.
- Optional: Apple's **App Resizability** skill (`xcrun agent skills export`). This skill runs it at Step 3 when it is available.

## Limits

- Apple publishes the displays' pixel sizes but not their point sizes. Point values in the guide are simulator measurements, for QA checks only.
- There is no documented way to drive device poses from UI tests, so pose testing is manual.
- The ArrangementView pane size-class issue on iOS 27.1 is a community observation, not something Apple has confirmed. The skill makes the agent test for it rather than assume it.

## Sources

Apple:

- [Designing for iPhone Duo (Human Interface Guidelines)](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo)
- [Preparing your app for iPhone Duo](https://developer.apple.com/documentation/technologyoverviews/preparing-your-app-for-iphone-duo)
- [iPhone Duo prepare page](https://developer.apple.com/iphone-duo/prepare/)
- Tech Talks 111461–111466

`references/production-guide.md` lists every Apple and community source in full.

This is not an Apple product, and Apple does not endorse it.

## License

[MIT](LICENSE). Apple, iPhone, Xcode and SwiftUI are trademarks of Apple Inc. The linked Apple documentation and the community articles belong to their respective owners. This repository only cites and summarizes them.
