---
name: iphone-duo-optimization
description: Use when optimizing a production iOS app (SwiftUI, UIKit, or mixed) for the foldable iPhone Duo, or when adopting the iOS 27.1 vertical bars, ArrangementView, ReservedRegion, or the hinge APIs. Triggers include "get my app ready for iPhone Duo", "optimize for the foldable iPhone", "toolbar went vertical after the 27.1 SDK", and "content crosses the fold".
---

# iPhone Duo Production Optimization

This skill coordinates the work. It does not hold the reference material itself. It tells you how to inspect a real project, decide what applies to it, change it safely, and prove the result.

Load these files when a step needs them, not all at once:

| File | Use it for |
|---|---|
| `references/production-guide.md` | Background, rules, and the code for each guide step (Steps 0–10) |
| `references/api-availability.md` | Each symbol's framework, minimum iOS version, and how that was verified |
| `references/runtime-observations.md` | Community-reported behavior. Every item has to be tested; none is guaranteed |
| `references/testing-matrix.md` | The device poses to test, the tools to use, and the format of the gate report |
| `scripts/` | Read-only helpers: build settings, SDK stamp, symbol check, layout audit |
| `examples/` | Swift samples that type-check against the iOS 27.2 SDK, and pure layout math with passing tests |

## Evidence levels

Tag every claim you report with one of these:

| Tag | Means |
|---|---|
| **[DOC]** | Apple documentation, HIG, technote, or the prepare page |
| **[SDK]** | Verified by compiling against the installed SDK |
| **[TALK]** / **[FORUM]** | An Apple Tech Talk, or an answer from Apple's Developer Technical Support on the forums |
| **[COMMUNITY-RUNTIME]** | Behavior someone observed. Must be tested |
| **[MEASURE]** | A simulator measurement. QA only, never used in code |
| **[RECOMMENDATION]** | Engineering advice, not an Apple requirement |

When sources conflict, trust them in this order: the installed SDK and compiler, then [DOC], then [TALK] and [FORUM], then community reports.

## Execution rules

1. **Inspect before modifying.** Identify the targets, app lifecycle (SwiftUI, UIKit, or mixed), deployment target, SDK, Swift version, navigation architecture, and layout approach.
2. **Audit before implementing.** Produce a findings report and a change plan. Don't edit source files until the user has seen the plan.
3. **Preserve the architecture.** Don't add UIKit to a SwiftUI app, or SwiftUI to a UIKit app, just to use a new API. Don't add a scene delegate to a SwiftUI-lifecycle app unless a feature you are adopting requires one.
4. **Verify APIs locally.** Run `scripts/check-duo-symbols.sh` and compile before relying on any symbol. Web pages, including these references, are only a draft.
5. **Respect the deployment target.** Never raise it as a side effect of the work. Gate newer APIs with `#available` and keep a fallback.
6. **Get approval before changing the build SDK or Xcode version.** The iOS 27.1 SDK switch goes in its own pull request, with nothing else in it.
7. **Make minimal changes.** Fix only the issues you found. Keep the existing navigation, state management, and behavior. Don't refactor anything else.
8. **Never detect "Duo".** Don't branch on the model, the idiom (as a proxy for available space), pixel sizes, measured point sizes, or `toolbarVerticalEdge` / `verticalBarEdge`. Use size classes, container bounds, and reserved regions.
9. **Follow the layout order:**
   1. System containers
   2. Size classes
   3. Safe areas
   4. `ArrangementView`
   5. `ReservedRegion`
   6. Hinge APIs

   Stop at the first one that works. Hinge APIs are for input and effects only, never layout.
10. **Don't guess.** Tag anything you know only from a community report, and test it before relying on it.
11. **Apply a recommendation only after confirming it fits** this project, its target SDK, its architecture, and the actual UI. Don't apply every item in the guide by default.
12. **Report completion accurately.** Keep what you implemented separate from what still needs simulator or device checks. Never claim the app is "optimized" until Step 9 has passed.

## Workflow

### 1. Discover

Run these read-only commands:

- `scripts/inspect-build-configuration.sh -scheme <S> [-project|-workspace …]`
- `scripts/check-duo-symbols.sh`
- `scripts/inspect-sdk-stamp.sh <App.app>`, if a build exists

From the code, record the app's lifecycle, navigation containers, custom bars, and two-pane screens. This covers guide Step 0.

### 2. Audit

1. Run `scripts/audit-layout-assumptions.sh <root>`.
2. Read the context around every match. The script can't tell a defect from a legitimate use.
3. Also check:
   - helper methods that hide device assumptions
   - storyboards and XIBs
   - fixed sizes in constraints
   - scrolling content that may cross the fold
4. Record a baseline in the iPhone Duo simulator (guide Step 1).

### 3. Classify

Write one findings report covering every match and observation:

| Field | Example |
|---|---|
| File and line | `Sources/UI/HomeView.swift:42` |
| Pattern | `UIScreen.main.bounds` |
| Classification | Layout assumption / legitimate platform use / runtime-dependent |
| Impact | Wrong size after the device opens or closes |
| Recommendation | Use the containing view's bounds |
| Confidence | Confirmed / likely / needs runtime test |
| Status | Unresolved / fixed / accepted (with reason) |

### 4. Plan

Group the fixes into independent, reviewable pull requests that follow the guide's step order:

| Guide step | Pull request |
|---|---|
| 2 | Prerequisites |
| 3 | Device assumptions |
| 4 | Standard containers |
| 5 | iOS 27.1 SDK switch and bar audit (needs approval) |
| 6 | `ArrangementView` |
| 7 | Reserved regions and scrolling content |
| 8 | Optional features |

For each pull request, state its risk, its fallback below iOS 27.1, and its tests. Show the plan and wait for approval.

### 5. Implement

- One pull request at a time.
- Read the guide step before you touch code, and reuse the patterns in `examples/`.
- Make the smallest change that fixes each finding.
- Put the [SDK 27 churn fixes](references/production-guide.md) (`@State` macro, `@ContentBuilder`) in their own commits. Don't label them Duo work.

### 6. Verify

After each pull request:

- Build the affected targets.
- Run the relevant tests. Put new layout math in pure functions with unit tests.
- Run the poses from `references/testing-matrix.md` that this pull request affects.
- Run the tests listed in `references/runtime-observations.md` for anything that relied on them.

### 7. Report

At each gate, list:

- the files changed, each with one line on what changed
- the build and test output
- the matrix results, each marked pass / fail / not run / simulator only
- the evidence level of each claim
- unresolved risks
- the checks that still need a device

## Product decisions: ask, don't choose

Ask the user before deciding any of these:

| Decision | Why |
|---|---|
| Vertical bar compression per screen (tab bar vs. toolbar items) | It changes which controls survive when space runs short |
| Restricting `ArrangementView` axes | It can hide the secondary pane |
| Disabling the vertical bar | Apple advises against overriding the default bar placement |
| `UIRequiresFullScreen` / `UIRequiresFullScreenIgnoredStartingWithVersion` | It changes which OS versions keep full-screen behavior |
| Orientation locks | They affect how the app behaves on the inner display |
| Changing the SDK or Xcode version | It affects the whole build |

## Release gate

- The iPhone Duo screenshots are uploaded:
  - outer display: 1398×2034 (portrait) or 2034×1398 (landscape)
  - inner display: 2007×2853 (portrait) or 2853×2007 (landscape)
- The live App Store Connect requirement has been checked. Apple words the April 2027 rule differently in different places.
- Every item in the guide's definition of done is met.
