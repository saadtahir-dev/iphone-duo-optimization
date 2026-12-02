# iPhone Duo Production Optimization Guide

Status as of 2 December 2026. This guide takes an existing production iOS app (SwiftUI, UIKit or mixed) from "runs on iPhone Duo" to "optimized for iPhone Duo". Follow the steps in order.

It merges three earlier documents:

- the Claude technical analysis
- the Cursor optimization brief
- the GPT governance review

Every correction from the Cursor brief and the GPT review was re-checked against Apple's documentation before going in. Where the earlier documents disagree, this guide follows Apple.

---

## How to use this guide

### Source tags

| Tag | Meaning | How much to trust it |
|---|---|---|
| **[DOC]** | Apple API reference, HIG, Technote, Technology Overview, the prepare page, or App Store Connect help | Specification |
| **[TALK]** | Apple Tech Talk 111461–111466 | Official; confirm signatures in the SDK |
| **[FORUM]** | Apple DTS answers in the iPhone Duo Group Lab thread | Official but informal |
| **[SDK]** | Checked by compiling against the installed Xcode 27.2 / iOS 27.2 SDK (see `references/api-availability.md` in the skill) | Ground truth for symbol names and minimum OS, for that SDK |
| **[COMMUNITY-RUNTIME]** | Behavior that named community authors observed on a runtime | Must be **tested**. Never treat it as a guarantee |
| **[MEASURE]** | Point sizes measured in the simulator | QA expectations only. **Never** use as layout constants |
| **[RECOMMENDATION]** | An engineering suggestion from this guide, such as an example implementation or a default choice | Not an Apple requirement. Apply it only when it fits the project |

### Precedence when sources conflict

1. Apple **[DOC]** wins over everything else.
2. The SDK actually installed and the compiler beat any web page. A page can document a symbol that your SDK lacks.
3. A runtime observation only shows what happened on one runtime. Test it on yours.

### Layout order

Apply layout work in this order, and stop at the first tool that solves the problem:

```
System containers → Size classes → Safe areas → ArrangementView → ReservedRegion → Hinge APIs
```

Hinge APIs are for **input and effects** only. Never use them for layout.

### Hard rules

- **Never detect "is this an iPhone Duo".**
  - Don't branch on the model string, `userInterfaceIdiom` (it stays `.phone` on the inner display), screen pixels, a fixed width or height, or `toolbarVerticalEdge` / `verticalBarEdge` (they are `nil` / `.unspecified` when the device is open in portrait).
  - Branch on size classes, container bounds and reserved regions instead.
- **Make each step a separate PR.** Never combine the iOS 27.1 SDK bump with any other change.
- **Leave unrelated code alone.** Don't refactor anything this guide doesn't ask you to change.

---

## Key facts

### SDK tiers

Your build SDK sets the app's Duo behavior. **[DOC] [prepare page](https://developer.apple.com/iphone-duo/prepare/)**

| Build SDK | On iPhone Duo |
|---|---|
| iOS 26 SDK or earlier | Runs and resizes, but in a compatibility frame. On the inner display it is centered with empty space around it. On the outer display it sits left of the status bar and camera. |
| iOS 27 SDK | Fills most of the inner display, but still avoids the status-bar edge. |
| **iOS 27.1 SDK or later** | Edge to edge. **System navigation bars, toolbars and tab bars move to a vertical strip on the side.** |

Apple's warning: "Before shipping an app build with the iOS 27.1 SDK, make sure your app's content adapts to the bars becoming vertical." Moving to the 27.1 SDK changes how the app looks and behaves. **Treat it as a release of its own.**

### Size classes

**[TALK 111461, FORUM]**

| Surface | Horizontal | Vertical |
|---|---|---|
| Outer display, portrait | compact | regular |
| Outer display, landscape | compact | compact |
| Inner display, any orientation | regular | regular |

- **Use this table as a baseline only.** Read the actual traits at runtime, and never use the table to work out which device the app is on.
- **Partly folded and fully open share the same size classes.** A size class never tells you whether the device is folded.
- **The outer display honors `UISupportedInterfaceOrientations`.** It behaves like any other iPhone.
- **The inner display does not.** Your app is scaled into it.
- **Moving between displays is only a trait change.** It is not a relaunch, so the process and its state must survive. **[FORUM]**

### Vertical bars

**[DOC] HIG and Technology Overview**

- **Where they appear:** on the outer display, and on the inner display in landscape.
- **Where they don't:** on the inner display in portrait, bars stay horizontal.
- **Which bars move:** only bars owned by a system container (`NavigationStack` or `NavigationSplitView` with `.toolbar`, `TabView`, `UINavigationController`, `UITabBarController`). A custom `UIToolbar`, `UINavigationBar` or `UITabBar` is ignored. A custom view placed *inside* a system toolbar (a `ToolbarItem` with a custom view, or `UIBarButtonItem(customView:)`) still takes part; set its `axisBehavior` to control whether it goes vertical.
- **Which side:** the side follows the hardware. It does not flip for right-to-left languages.
- **Which items go vertical:**
  - Only items with an icon.
  - Items with only a title, and custom views, stay horizontal by default.
  - Items overflow from the bottom up.
- **Special contexts:**
  - Inspectors: always horizontal.
  - Split views: only the detail column goes vertical.
  - Sheets on the outer display: vertical by default.
  - Sheets on the inner display: vertical only for trailing placement.
- **What you control:** you can disable the vertical bar, change how it compresses, and set each item's axis. You **cannot** force the vertical bar on or choose its edge. **[DOC]**; [DevelopersIO tested this](https://dev.classmethod.jp/en/articles/ios27-1-iphone-duo-vertical-bar/).

### Reserved regions

**[DOC] [ReservedRegion](https://developer.apple.com/documentation/swiftui/reservedregion)**

- **Two kinds:**
  - `.division` is the fold.
  - `.occlusion` is a camera, the Dynamic Island, or similar.
- **When the fold counts:**
  - The division is **active when the device is partially open or closed**.
  - When the device is **fully open** it is inactive, and a default query returns **no** division at all.
  - Pass `.includeInactive` to also get inactive regions. An inactive region still has a frame, which you can use to keep the layout from jumping when the region turns active.
- **Cameras:** the outer camera is always active. The inner camera is active only while in use.
- **Frames:**
  - Frames are in the coordinate space of the view you query, in points.
  - Frames **already include margins**, so don't add the margins again.
  - Default `layoutDirectionBehavior` is `.mirrors`.
- **Scrolling content is not protected.** Lists, tables, scroll views and collection views **do not split content around a division by default**, so a row can run across the fold.
- **Before using a region, check four things:** its `kind`, `isActive`, whether its frame intersects the area you are laying out, and that you are comparing frames in the same coordinate space. An inactive region is not relevant to every layout.
- **Safe areas and reserved regions solve different problems.**
  - `safeAreaInsets` and `safeAreaLayoutGuide` keep content clear of system UI: bars, the status bar and the home indicator.
  - Reserved regions are for custom layouts that must avoid a specific hardware area: the fold or a camera.
  - Use the safe area first. Reach for reserved regions only for custom chrome.

### Multitasking

- **Split View is supported:** every app takes part, with two apps side by side on the inner display.
- **Stage Manager is not supported.**
- **There is no API to set a scene's size.** You can only observe it. **[FORUM]**
- **Multiple windows are supported:** this is the first iPhone that allows multiple windows of the same app. New windows can be created on the inner display only. **[TALK 111464, FORUM]**
- **`UIRequiresFullScreen` does not prevent resizing.** iPhone Duo honors the key, but the app still resizes when the device opens or closes. **[FORUM]** With the iOS 27 SDK, the key no longer opts you out of resizing anywhere ([TN3192](https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key)). Plan to remove it.

---

## Step 0: Preflight. Check what you have.

**Goal:** know the project's real SDK and deployment target, and confirm the Duo APIs exist in the installed SDK. Web documentation is only a draft; the compiler on your machine is what counts.

1. **Read the build settings.**

   ```bash
   xcodebuild -showBuildSettings -scheme <Scheme> | grep -E 'SDK_VERSION|IPHONEOS_DEPLOYMENT_TARGET|SWIFT_VERSION'
   xcodebuild -version
   ```

2. **Check the SDK stamped into a built binary.** If the stamp says less than 27.1, you get "half Duo" behavior: no vertical bars, and empty reserved-region queries. [COMMUNITY-RUNTIME, Blake Crosley]

   ```bash
   otool -l "<Path>/<App>.app/<App>" | grep -A4 LC_BUILD_VERSION   # look for: sdk 27.1 (or later)
   ```

3. **Confirm the symbols compile.** Paste `ArrangementView`, `ReservedRegion`, `onHingeChange(isEnabled:_:)` and `toolbarVerticalBehavior` into a scratch file and build. If they don't compile, install Xcode 27.1 or later before continuing.
4. **Write down any deployment target below 27.1.** Every Duo API in Steps 5–7 then needs `#available(iOS 27.1, *)` (or the symbol's actual availability) and a fallback.

**Done when** you know the SDK version, the deployment target, and which Duo symbols compile.

---

## Step 1: Baseline. Change nothing yet.

**Goal:** see how the current build behaves on iPhone Duo.

1. Open the **iPhone Duo simulator** in Device Hub (Xcode 27.1, iOS 27.1 runtime). **[DOC] [Device Hub](https://developer.apple.com/documentation/xcode/interacting-with-your-app-in-device-hub)**
   - Use the pose buttons under the bezel: **Closed**, **Partially Open**, **Open**.
   - Hold **Option** and drag the slider to set any hinge angle.
   - Rotate left and right.
2. Record every main screen in each pose. Look for:
   - bars that are clipped or doubled
   - letterboxing (empty borders around the app)
   - content under the outer camera
   - rows or controls crossing the fold
   - state lost on fold or unfold
   - layouts stretched when the size class changes
3. **Change the pose while you interact** (scrolling, typing, with a sheet open). Static screenshots miss state loss. [COMMUNITY-RUNTIME, SwiftLee]
4. Turn the findings into a checklist per screen. That checklist is how you verify Step 9.

**Done when** every main screen has a recorded baseline in every pose.

---

## Step 2: Prerequisites

**Goal:** remove the blockers. None of these changes what the user sees.

| Check | Action | Source |
|---|---|---|
| Launch screen | It is required from iOS 27 on. App Store uploads without one are rejected with `ITMS-90870` | [TN3208](https://developer.apple.com/documentation/technotes/tn3208-preparing-your-apps-launch-screen-to-meet-app-store-requirements) |
| `UIRequiresFullScreen` | Audit it and plan its removal. Don't add `UIRequiresFullScreenIgnoredStartingWithVersion` without a product decision: a value of 27 or lower makes the app fully resizable on iOS 27 | [TN3192](https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key) |
| Scene lifecycle | Depends on the architecture. **UIKit app on the legacy app-delegate lifecycle:** migrate to the scene-based lifecycle (`UIWindowSceneDelegate`), which multiple windows and scene accessories need. **SwiftUI app lifecycle:** it already uses scenes; inspect its `WindowGroup` and scene configuration, and change nothing unless a feature you are adopting requires it. **Mixed app:** keep the existing architecture unless a specific requirement forces a change. Never add a UIKit scene delegate to a SwiftUI app just to use a new API | [WWDC25 282](https://developer.apple.com/videos/play/wwdc2025/282/) |
| iPad orientations | The iPad declaration should list all four orientations | Apple App Resizability skill |

**Done when** the launch screen is present, the full-screen key has a decision, and the app uses the scene lifecycle.

---

## Step 3: Remove device assumptions (iOS 27 SDK is fine)

**Goal:** make the app resize correctly at any size. This is not Duo-specific. It also pays off on iPad, in iPhone Mirroring and in Split View.

**Tooling:** Xcode 27.1 ships Apple's **App Resizability** agent skill. In Xcode, ask the coding assistant "get my app ready for iPhone Duo". Outside Xcode, run `xcrun agent skills export`. Apple says it "finds most issues, but not all of them", so review every diff it produces.

Search for each pattern and replace it:

```bash
grep -rnE 'UIScreen\.main|mainScreen|UIDevice\.current\.orientation|statusBarOrientation|interfaceOrientation|userInterfaceIdiom|UI_USER_INTERFACE_IDIOM|safeAreaInsets\.(left|right|top|bottom) \* 2|== (844|852|874|932|956)' --include='*.swift' --include='*.m' --include='*.mm' .
```

| Pattern | Replace with | Source |
|---|---|---|
| `UIScreen.main` (deprecated in iOS 26) | `view.bounds`, `window.bounds`, `view.window?.windowScene?.screen`, `traitCollection.displayScale` | [DOC](https://developer.apple.com/documentation/uikit/uiscreen/main) |
| `UIWindow(frame: UIScreen.main.bounds)` | `UIWindow(windowScene:)` | prepare page |
| Orientation enums used for layout | Size classes, or comparing the width and height of the available bounds | prepare page |
| `userInterfaceIdiom` used for layout | `horizontalSizeClass` / `verticalSizeClass` | Technology Overview |
| `horizontalSizeClass == .regular` treated as "this is an iPad" | Treat it as "there is room", nothing more | prepare page |
| Fixed device heights (`== 844`, and so on) | Delete; use the container's size | prepare page |
| Symmetric safe-area math (`left * 2`) | `bounds.inset(by: safeAreaInsets)` | TALK 111461 |
| Hard-coded bar heights (20/44/49/64/83/88/34) | `safeAreaLayoutGuide` | Apple skill |
| Window size cached at launch | Re-read it during layout or on a geometry change | prepare page |
| `.scaleAspectFill` / `.aspectRatio(contentMode: .fill)` on full-bleed media | Check them under the outer camera and at new aspect ratios | prepare page |

**Replacement code:**

```swift
// Scale
let scale = traitCollection.displayScale           // UIKit
@Environment(\.displayScale) private var scale     // SwiftUI

// "There is room" (nil size class falls back to narrow)
@Environment(\.horizontalSizeClass) private var hSize
var isWide: Bool { hSize == .regular }             // not `!= .compact`

// Asymmetric safe areas: the vertical bar adds inset on ONE side only
let contentWidth = view.bounds.inset(by: view.safeAreaInsets).width
```

**UIKit:** read traits inside `layoutSubviews`, `viewWillLayoutSubviews`, `updateProperties()` or `updateConstraints`. [Automatic trait tracking](https://developer.apple.com/documentation/uikit/automatic-trait-tracking) then re-runs that code when the trait changes. For values computed elsewhere, use `registerForTraitChanges(_:handler:)` (iOS 17+).

**SwiftUI:** to switch between horizontal and vertical stacks without throwing away view state, use `AnyLayout`:

```swift
let layout = hSize == .regular ? AnyLayout(HStackLayout()) : AnyLayout(VStackLayout())
layout { Artwork(); Details() }
```

### The search is only a starting point

The search above does not cover everything. It misses:

- storyboards and XIBs
- `Info.plist` and `.xcconfig` files
- C and C++ sources
- generated code and package dependencies
- assumptions hidden behind helper methods, such as `isSmallPhone()`

It also can't tell a problem from a legitimate use. Use `scripts/audit-layout-assumptions.sh` from the skill, which searches all of these file types, and then **classify every match**.

**Idiom checks.** Never use idiom as a stand-in for available space, or to detect a device model. Keep an idiom check only for behavior that really is platform-specific, and read it from the local environment or trait collection, not `UIDevice.current`. In multi-window and adaptive contexts the two can differ.

### Findings report

Record one entry per match:

| Field | Example |
|---|---|
| File and line | `Sources/UI/HomeView.swift:42` |
| Pattern | `UIScreen.main.bounds` |
| Classification | Layout assumption / legitimate platform use / needs runtime test |
| Impact | Wrong size after the device opens or closes |
| Recommendation | Use the containing view's bounds |
| Confidence | Confirmed / likely / needs runtime test |
| Status | Unresolved / fixed / accepted (with reason) |

**Done when:**

- every match has been classified
- layout-driving assumptions have been removed, or justified in the report
- every remaining match has a recorded reason
- the app looks right in the resizable iPhone simulator and in iPhone Mirroring at extreme sizes

---

## Step 4: Use standard containers

**Goal:** let the system handle the vertical bars, the fold-aware split columns and the presentations.

| Need | SwiftUI | UIKit |
|---|---|---|
| List and detail | `NavigationSplitView` | `UISplitViewController` |
| Push navigation | `NavigationStack` | `UINavigationController` |
| Tabs | `TabView` | `UITabBarController` |
| Sidebar on the inner display (iOS 27.0) | `.tabViewStyle(.sidebarAdaptable)` + [`defaultTabBarPlacement(.sidebar)`](https://developer.apple.com/documentation/swiftui/view/defaulttabbarplacement(_:)) | `tabBarController.sidebar.preferredPlacement = .sidebar` |
| Bars | `.toolbar` inside a navigation container | `navigationItem` / `toolbarItems` on a child view controller |

**What these containers do for you:**

- Split views adapt their columns and margins to the available space and the reserved regions. Don't assume they make the columns equal widths.
- Alerts, action sheets, context menus, popovers and sheets move to avoid the fold.

**Custom bars:**

- **Custom tab bar:** no API can move it. Either migrate to `TabView` / `UITabBarController`, or reposition it yourself with reserved regions (Step 7). **[FORUM]**
- **Custom toolbar or navigation bar:** move its items onto the navigation container's bars.

**Done when** every bar the app shows belongs to a system container, or is on an explicit list of custom bars that Step 7 will handle.

---

## Step 5: Move to the iOS 27.1 SDK (its own PR)

**Goal:** turn on edge-to-edge layout and the vertical bars, and make every screen work with them.

**Do this first:** get approval from the project owner before changing `SDKROOT` or the Xcode version. Do not raise the **deployment target**; only the build SDK changes.

**Isolate SDK breakage.** The SDK 27 move also brings changes to SwiftUI that have nothing to do with the Duo:

- `@State` is now a macro. Code can fail with "variable used before being initialized" or "invalid redeclaration". **Don't fix this by reordering the assignments in `init`**; follow Apple's migration notes.
- The unified `@ContentBuilder` can make `overlay`/`background` overloads ambiguous.

Fix these in a commit before the Duo work, and don't call them "Duo optimization".

### 5a. Audit the toolbar items on each screen

1. **Give every item a meaningful title, and an SF Symbol where one fits.**
   - Items with only a title never go vertical. Overflow menus show both the title and the icon.
   - Don't invent icons for controls that carry information as text, such as a cart total. Let those stay horizontal on purpose.
   - A sheet with only a text "Done" button reserves an empty vertical bar. [COMMUNITY-RUNTIME, Blake Crosley]
2. **Back or Close goes on top:**
   - SwiftUI: `ToolbarItem(placement: .cancellationAction)`.
   - UIKit: `navigationItem.leftItemsSupplementBackButton = false` plus `leadingItemGroups`.
3. **Prominent actions such as Done go next:**
   - SwiftUI: `.topBarPinnedTrailing` (iOS 27.0).
   - UIKit: `navigationItem.pinnedTrailingGroup`.
4. **Priorities:** set `visibilityPriority(.high)` on frequent actions (Compose, New) and on badged items.
   - Items overflow from the bottom up by default.
   - The HIG says to set priorities on whole groups first, then on items within a group.
   - Apple does not document exactly how a group's priority combines with its items' priorities. **Check the overflow order in the simulator** rather than assuming it.
5. **Custom views:**
   - Use `axisBehavior(.verticalPreferred)` only when the view fits the strip's fixed width.
   - Use `.horizontalOnly` for items that switch between a symbol and text, such as Select/Done.
   - Don't mark text-only items `.verticalPreferred`, because they overflow the strip. [COMMUNITY-RUNTIME, DevelopersIO]
6. **Overflow:** fold any custom "…" menu into `ToolbarOverflowMenu` / `additionalOverflowItems`. Use the ellipsis only for overflow.
7. **Compression is a product decision.** First identify the screen's primary navigation and its primary task actions. Then pick a behavior:

   | Option | What it keeps when space runs out | Consequence |
   |---|---|---|
   | `.automatic` (default) | The tab bar; toolbar items overflow first | Tabs stay one tap away; task actions move into the overflow menu |
   | `.prefersToolbarItems` / `.prefersBarItems` | Toolbar items; the tab bar is minimized | Task actions stay visible; switching tabs takes an extra step |
   | `.prefersTabBar` | The tab bar, explicitly | Same as the default, but stated |

   Set it with `toolbarVerticalCompressionBehavior(_:)` (SwiftUI) or `navigationItem.verticalBarCompressionBehavior` (UIKit). The HIG's own examples: keep tabs on navigation-focused screens, keep toolbar items on task-focused screens. Record the choice for each screen.
8. **Opt out sparingly:** use `toolbarVerticalBehavior(.disabled)` / `preferredVerticalBarBehavior = .disabled` only for Calculator-style single screens or sheets with a single button. The HIG: "In general, don't override the default bar placement."
9. **Hero art:** extend it under the strip with `backgroundExtensionEffect()` / `UIBackgroundExtensionView` (iOS 26).
10. **Spacing:** group items with `ToolbarItemGroup` / `UIBarButtonItemGroup` instead of fixed spacers. Flexible spacers have zero size in the vertical bar.

### SwiftUI

```swift
NavigationStack {
    MessageList()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark") { dismiss() }
            }
            ToolbarItem(placement: .topBarPinnedTrailing) {
                Button("Done", systemImage: "checkmark") { save() }
            }
            ToolbarItem {
                Button("Compose", systemImage: "square.and.pencil") { compose() }
            }
            .visibilityPriority(.high)
            ToolbarItem {
                ProfileBadgeView()
            }
            .axisBehavior(.verticalPreferred)   // iOS 27.1
            ToolbarOverflowMenu {
                Button("Scan", systemImage: "doc.viewfinder") { }
            }
        }
}
```

### UIKit

```swift
navigationItem.leftItemsSupplementBackButton = false
navigationItem.leadingItemGroups = [UIBarButtonItemGroup(barButtonItems: [closeItem], representativeItem: nil)]
navigationItem.pinnedTrailingGroup = UIBarButtonItemGroup(barButtonItems: [doneItem], representativeItem: nil)
composeItem.visibilityPriority = .high           // iOS 27.0
profileItem.axisBehavior = .verticalPreferred    // iOS 27.1
navigationItem.verticalBarCompressionBehavior = .prefersBarItems  // iOS 27.1, task screen
```

### 5b. Custom UI that floats near the bar

Read the edge where the system places the vertical bar, and align your custom element away from it. Don't add your own padding on top: the safe area already covers the bar.

```swift
@Environment(\.toolbarVerticalEdge) private var barEdge   // HorizontalEdge?, nil = no vertical bar
FloatingPalette()
    .frame(maxWidth: .infinity, alignment: barEdge == .trailing ? .leading : .trailing)
```

In UIKit, read `traitCollection.verticalBarEdge` (`.leading`, `.trailing` or `.unspecified`) inside `viewWillLayoutSubviews` or `updateProperties()`.

**Done when** every screen has been checked in the outer display (both orientations) and in inner landscape, the custom UI respects the vertical bar, and nothing is clipped or overlapping.

---

## Step 6: Fold-aware two-pane layouts with ArrangementView

**Goal:** screens with two related panes keep both panes clear of the fold.

**When to use it:** the screen is already an `HStack` or `VStack` of two panes (convert it to `.split`), or a `ZStack` foreground over background (convert it to `.overlay`). **[DOC] HIG**

**Where it goes:**

- Inside a navigation container.
- **Never** inside a `List`, a `ScrollView` or a `NavigationSplitView` column, and with no navigation container inside it.

### Styles

- **Split:**
  - Puts the panes side by side when the container is wider than tall, and stacks them when it is taller than wide.
  - Keeps the panes on separate sides of the fold.
  - `.split.axes(...)` restricts it to one axis.
  - If it can't split along an allowed axis, for example when the device is closed in landscape with the horizontal axis disallowed, it shows only the primary pane. Choose which view is primary on purpose. **[DOC, TALK 111463]**
- **Overlay:**
  - Layers the primary pane over the secondary pane when there is no active division.
  - When the device is partially open, puts the primary in the trailing or bottom region and the secondary in the leading or top region.

### SwiftUI (iOS 27.1)

```swift
NavigationStack {
    ArrangementView {
        VStack { PlayerView() }          // see the 27.1 pane size-class note below
            .splitArrangementLayoutRatio(0.6)
    } secondary: {
        VStack { UpNextView() }
    }
    .arrangementViewStyle(.split)        // no axis restriction: both panes in every orientation
}
```

**Restricting the axis is a product decision.**

- `.split.axes(.horizontal)` forbids stacking. When the container is taller than it is wide, for example the inner display in portrait, the arrangement can't split, so it **shows only the primary view**.
- Restrict the axis only when the product accepts that, and give people another way to reach the secondary content, such as a toolbar button that opens it in a sheet.
- `examples/ArrangementExamples.swift` in the skill has both versions.

### Tuning modifiers

All are [DOC], iOS 27.1. They are listed under [View Layout](https://developer.apple.com/documentation/swiftui/view-layout).

| Modifier | Use |
|---|---|
| `splitArrangementLayoutRatio(_:)` | Preferred share of the split axis |
| `splitArrangementLayoutRatio(minHorizontal:idealHorizontal:maxHorizontal:minVertical:idealVertical:maxVertical:)` | Ratio bounds per axis |
| `splitArrangementLayoutSize(minWidth:idealWidth:maxWidth:minHeight:idealHeight:maxHeight:)` | Absolute size limits for a pane |
| `splitArrangementFixedLayoutSize(horizontal:vertical:)` | Keep a pane at its ideal size on an axis |
| `overlayArrangementEdge(_:)` | The edge an overlay pane moves to in landscape |
| `@Environment(\.splitArrangementAxis)` (`Axis?`) | Lets a pane change its inner layout depending on the split axis |
| `@Environment(\.overlayArrangementZIndex)` (`Int`) | Switch between a collapsed and an expanded view in an overlay |

```swift
struct DetailsView: View {                       // Apple's example
    @Environment(\.splitArrangementAxis) var axis
    var body: some View {
        let layout: AnyLayout = axis == .horizontal ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
        layout { Artwork(); Metadata() }
    }
}
```

### UIKit (iOS 27.1)

```swift
let arrangementVC = UIArrangementViewController()
let nav = UINavigationController(rootViewController: arrangementVC)
arrangementVC.setViewController(PlayerViewController(), for: .primary)
arrangementVC.setViewController(UpNextViewController(), for: .secondary)
arrangementVC.updateArrangement(.split)
let isCollapsed = (arrangementVC.state(for: .primary)?.zIndex ?? 0) > 0   // overlay state
```

The SwiftUI sizing modifiers above have no UIKit counterparts that I could confirm. Check `UISplitArrangement` / `UIOverlayArrangement` in your SDK before you assume one exists.

### Size classes inside a pane [COMMUNITY-RUNTIME]

Source: [Sarunw](https://sarunw.com/posts/arrangementview-inner-size-classes/), corroborated by Chad Etzel.

- **The split axis turns compact inside each pane.** Side by side, the pane's width is compact; stacked, its height is compact. So a pane on the regular×regular inner display can still report compact width. Branch on the pane's own environment.
- **On iOS 27.1, the top view of a pane reads the window's size classes.** The view you pass directly as primary or secondary sees the window, while nested children see the pane. Community testers report this is fixed on 27.2; Apple has not confirmed either the bug or the fix.
- **Mitigation:** wrap pane content in `VStack { }` (as in the example above), or read the window's traits outside the arrangement and pass them in.
- **Regression test (required):**
  1. Put a size-class reader on the top-level pane view, and the same reader on a nested child.
  2. Run on the iOS 27.1 **and** 27.2 runtimes, both side by side and stacked.
  3. The test fails if the two readers disagree on 27.2, or if a narrow pane picks the wide layout without intent.

**Fallback below iOS 27.1:**

```swift
@ViewBuilder var playerLayout: some View {
    if #available(iOS 27.1, *) {
        ArrangementView { VStack { PlayerView() } } secondary: { VStack { UpNextView() } }
            .arrangementViewStyle(.split)
    } else {
        ViewThatFits { HStack { PlayerView(); UpNextView() }; PlayerView() }
    }
}
```

**Done when** every two-pane screen keeps both panes readable when the device is partially open, in both orientations, and the pane size-class regression test passes.

---

## Step 7: Reserved regions for custom chrome, and an audit of scrolling content

**Goal:** custom bars, HUDs, full-bleed media and grids stay clear of the fold and the cameras.

**Only use reserved regions for:**

- custom bars and tab bars
- edge-to-edge game or media HUDs
- grids that need a stable column count
- scrolling content that crosses the fold

Everything else should already be covered by Steps 4–6.

**[FORUM]** Touches inside a reserved region your app doesn't handle "are suppressed or may not register as expected."

### APIs (iOS 27.1)

| SwiftUI | UIKit |
|---|---|
| `GeometryProxy.reservedRegions(kind:options:layoutDirectionBehavior:)` | `UIView.reservedRegions(kind:options:)` |
| `ReservedRegion` (`id`, `kind`, `frame`, `margins`, `isActive`) | `UIView.ReservedRegion` |
| `.division`, `.occlusion`; `.includeInactive` | same |

You can query the regions from `GeometryReader` or from `onGeometryChange(for:of:action:)`. **[TALK 111463]**

### Avoid the outer camera with a custom top bar

Apple's example:

```swift
GeometryReader { proxy in
    let regions = proxy.reservedRegions(kind: .occlusion)
    let barFrame = CGRect(x: 0, y: 0, width: proxy.size.width, height: 60)
    let topInset = regions.filter { $0.frame.intersects(barFrame) }.map(\.frame.maxY).max() ?? 0
    ControlBar().frame(height: 60).padding(.top, topInset).frame(maxHeight: .infinity, alignment: .top)
}
```

The same in UIKit (Apple's example):

```swift
override func updateConstraints() {
    let regions = reservedRegions(kind: .occlusion)
    let barFrame = CGRect(x: 0, y: 0, width: bounds.width, height: barHeight)
    topConstraint.constant = regions.filter { $0.frame.intersects(barFrame) }.map(\.frame.maxY).max() ?? 0
    super.updateConstraints()
}
```

### Audit scrolling content

**[DOC]** Scrolling containers don't avoid the fold by default.

For each `List`, `ScrollView`, `LazyVGrid` and `UICollectionView`, ask: does a row or cell crossing the fold, with the device partially open, hurt readability or tap targets?

- **Text feeds and articles:** usually fine. The HIG says not to move continuously scrolling content.
- **Grids of tappable items, or wide cards:** fix them. Use an even number of columns centered **on the division frame**, not on the content. Or split the grid into two arranged panes.

**The fold's direction matters:**

- **Vertical fold** (book pose): columns can sit on each side of it.
- **Horizontal fold** (laptop pose): rows scroll *through* it, and no column spacing can prevent that. Either accept it (the HIG says continuously scrolling content shouldn't be displaced), or put the scroll view into one pane of an `ArrangementView`.

[RECOMMENDATION] The example below is built only from documented APIs and type-checks against the iOS 27.2 SDK. It handles both fold directions:

- The pane geometry comes from `panes(in:division:)`, a pure helper with eight passing unit tests (Step 9). It handles a non-zero origin, clamping to the bounds, inactive zero-width folds, and both fold directions.
- Geometry is measured on the scroll view, not its content, so it doesn't change while scrolling.
- The content rectangle starts after the horizontal safe-area inset, which is where the vertical bar sits.

```swift
@available(iOS 27.1, *)
struct FoldAwareGrid<Item: Identifiable, Cell: View>: View {
    let items: [Item]
    @ViewBuilder let cell: (Item) -> Cell
    @State private var foldLayout = FoldLayout(content: .zero, division: nil)

    var body: some View {
        ScrollView {
            let split = panes(in: foldLayout.content, division: foldLayout.division)
            if split.count == 2, split[0].minY == split[1].minY {          // vertical fold
                HStack(alignment: .top, spacing: split[1].minX - split[0].maxX) {
                    LazyVStack { ForEach(column(0)) { cell($0) } }.frame(width: split[0].width)
                    LazyVStack { ForEach(column(1)) { cell($0) } }.frame(width: split[1].width)
                }
            } else {                                                        // horizontal fold or none
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                    ForEach(items) { cell($0) }
                }
            }
        }
        .onGeometryChange(for: FoldLayout.self) { proxy in
            let insets = proxy.safeAreaInsets
            let content = CGRect(x: insets.leading, y: 0,
                                 width: proxy.size.width - insets.leading - insets.trailing,
                                 height: proxy.size.height)
            return FoldLayout(content: content,
                              division: proxy.reservedRegions(kind: .division).first?.frame)
        } action: { foldLayout = $0 }
    }

    private func column(_ index: Int) -> [Item] {
        items.enumerated().filter { $0.offset % 2 == index }.map(\.element)
    }
}

private struct FoldLayout: Equatable, Sendable {
    var content: CGRect
    var division: CGRect?
}
```

It still needs checking in the iPhone Duo simulator in every pose, with the vertical bar on each side. I type-checked it but have not run it on a device.

**Done when** no custom chrome sits under a camera, and no tappable cell crosses the fold when the device is partially open.

---

## Step 8: Optional features

These only add product value; none is needed to count as "optimized".

### Hinge input [DOC, iOS 27.1]

Use it for effects, games or live readouts. **Never for layout.** Status is closed, partially open or fully open; updates arrive at a pace the system sets; and no API fires at exactly 90°.

```swift
// SwiftUI: onHingeChange(isEnabled:_:), DeviceHinge, DeviceHingeContext
@State private var hinge: DeviceHinge?
SomeView()
    .onHingeChange { _, newContext in hinge = newContext.hinge }   // nil hinge = no hinge here
```

```swift
// UIKit: UIHingeInteraction, UIHinge. UIHinge.angle is a CGFloat in radians [SDK header].
let interaction = UIHingeInteraction { [weak self] _, update in
    guard let self, let hinge = update.hinge else { return }   // nil: no hinge in this hierarchy
    self.updateEffect(angle: hinge.angle, status: hinge.status)
}
view.addInteraction(interaction)
```

### Camera apps [DOC, SDK]

| API | Framework | Notes |
|---|---|---|
| `AVCaptureDeviceDirectionCoordinator`, `AVCaptureDeviceDirectionMap` | **AVKit** (`import AVKit`) | Reports which way each camera faces as the device folds. Its callback arrives while the session is running, so reconfigure the session off the main actor (Apple's sample uses an actor) |
| `AVCaptureDevice.activePrimaryConstituent` | **AVFoundation** | Optional, iOS 15+. It is `nil` until the session runs, and it **changes** as the virtual camera switches physical cameras. Never cache it |
| `CameraCaptureAccessory` + `sceneAccessory(content:)` | SwiftUI | iOS 27.1 / 27.0. Shows content on the outer display, such as a teleprompter, while the inner display captures. Availability: [DOC] |
| `UISceneAccessory.cameraCapture(sceneConfiguration:)` and `cameraCapture(sceneConfiguration:userInfo:)`, registered with `registerSceneAccessory(_:)` | UIKit | iOS 27.1 [SDK]. Needs a `UISceneConfiguration` whose `delegateClass` builds the accessory's window. `userInfo` arrives as `connectionOptions.sceneAccessoryUserInfo` |

**The virtual front camera.** Apple's discovery configuration returns the virtual front camera on iPhone Duo. That depends on these device types; not every `.front` query returns it.

```swift
let discovery = AVCaptureDevice.DiscoverySession(
    deviceTypes: [.builtInWideAngleCamera, .builtInUltraWideCamera],
    mediaType: .video,
    position: .front
)
```

**Accessory availability.** The system decides whether and where an accessory appears: only while the app is full screen on the inner display, with an active capture session. Observe availability with `onAvailabilityChange` (SwiftUI) or `UISceneAccessoryRegistration.isAvailable` (UIKit), and disable the related controls when it is unavailable.

Full examples are in `examples/HingeAndCameraExamples.swift` in the skill. Guides:

- [Choosing a camera by direction](https://developer.apple.com/documentation/avkit/choosing-a-camera-by-the-direction-it-faces)
- [Camera capture accessory](https://developer.apple.com/documentation/avfoundation/registering-a-camera-capture-accessory-on-iphone-duo)
- [`UISceneAccessory.cameraCapture(sceneConfiguration:)`](https://developer.apple.com/documentation/uikit/uisceneaccessory/cameracapture(sceneconfiguration:))

### Multiple windows [TALK 111464]

New windows can be created on the inner display only. Handle the error when a scene request fails.

**Done when** each optional feature you adopted has been tested in every pose, or you have decided to skip it.

---

## Step 9: Verification. Pass this before calling the app optimized.

### Pose matrix, for every main screen

- [ ] Outer display: portrait and landscape
- [ ] Inner display: portrait and landscape
- [ ] Partially open like a book, and like a tent or standing
- [ ] Split View with the app on the **left** and on the **right** (the vertical bar switches sides). In the simulator, drag the app by its home indicator.
- [ ] Fold and unfold mid-task: scroll position, focus, open sheet and playback all survive
- [ ] Inner camera active (FaceTime or a camera app): the occlusion is avoided
- [ ] Keyboard shown: items overflow in your priority order
- [ ] Largest Dynamic Type size, and Reduce Transparency (it adds a background to the vertical bar)
- [ ] Right-to-left locale: the vertical bar stays on the camera's physical edge
- [ ] A non-Duo iPhone (large model, landscape included) and iPad show no regressions
- [ ] Pane size-class regression test (Step 6) on 27.1 and 27.2

### Automated tests

As of 2 December 2026, **the Apple documentation I reviewed shows no public API for automating pose or hinge-angle changes** from UI tests or `devicectl`. Plan manual passes through the pose matrix. Push your layout logic into pure functions you can unit-test, and use trait overrides in snapshot tests.

This pure helper uses the bounds' own origin and clamps the division to them. All eight Swift Testing cases pass (run with `swift test` on macOS):

```swift
import CoreGraphics

func panes(in bounds: CGRect, division: CGRect?) -> [CGRect] {
    guard let division else { return [bounds] }
    let fold = division.intersection(bounds)
    guard !fold.isNull, fold.width > 0, fold.height > 0 else { return [bounds] }

    if fold.height >= fold.width {                       // vertical fold: side by side
        let leading = CGRect(x: bounds.minX, y: bounds.minY,
                             width: fold.minX - bounds.minX, height: bounds.height)
        let trailing = CGRect(x: fold.maxX, y: bounds.minY,
                              width: bounds.maxX - fold.maxX, height: bounds.height)
        return [leading, trailing].filter { $0.width > 0 }
    }
    let top = CGRect(x: bounds.minX, y: bounds.minY,      // horizontal fold: stacked
                     width: bounds.width, height: fold.minY - bounds.minY)
    let bottom = CGRect(x: bounds.minX, y: fold.maxY,
                        width: bounds.width, height: bounds.maxY - fold.maxY)
    return [top, bottom].filter { $0.height > 0 }
}
```

The tests (`examples/PaneGeometryTests.swift` in the skill) cover:

- no division
- a vertical division
- a horizontal division
- a non-zero origin
- a division outside the bounds
- an inactive zero-width division
- a division at the edge
- an off-center division

### Rough window sizes to expect [MEASURE]

Simulator measurements by Sarunw and Blake Crosley. Use them as expectations in QA only, **never** in code.

| Pose | Window size (pt) | Size classes (H / V) |
|---|---|---|
| Closed, portrait | ≈ 466 × 678 | compact / regular |
| Closed, landscape | ≈ 678 × 466 | compact / compact |
| Open, portrait | ≈ 669 × 951 | regular / regular |
| Open, landscape | ≈ 951 × 669 | regular / regular |

Other measurements:

- Vertical bar column: ≈ 84 pt wide. Expo measured the same value.
- Fold band (when queried with inactive regions): ≈ 40 pt.
- Outer camera occlusion: ≈ 37 × 37 pt.

### Limits of the simulator

- StandBy and most app extensions are unavailable in the Duo simulator runtime [COMMUNITY-RUNTIME, citing the Xcode 27.1 release notes].
- Cameras, reachability and widgets behave differently from hardware.
- **Test on a device before you ship.**

**Done when** every box is ticked on the simulator and the critical flows have also passed on a device.

---

## Step 10: Ship

1. **Screenshots** ([App Store Connect specs](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)) [DOC]:
   - Outer display: 1398 × 2034 / 2034 × 1398 px.
   - Inner display: 2007 × 2853 / 2853 × 2007 px.
   - Capture them from Device Hub.
2. **Badge:** submitting Duo screenshots adds an iPhone Duo badge to the product page. [DOC]
3. **Deadline: April 2027.** The two Apple sources word the rule differently:
   - App Store Connect requires Duo screenshots "for any app using the iOS 27.1 SDK or later".
   - Apple News says "any apps or games submitted".

   **Release gate: check the live App Store Connect requirements before every submission.** Don't assume the discrepancy has been settled.
4. **Preview and featuring:** App Store Connect has a preview tool for iPhone Duo, and the prepare page links to the featuring nomination.

### Definition of done

1. The app is built with the iOS 27.1 SDK or later (verified with `otool`) and fills both displays edge to edge.
2. No layout depends on idiom, orientation enums, the model, fixed pixels or point sizes, or the vertical bar edge.
3. All bars belong to system containers. Items have icons and titles, priorities, and deliberate compression and overflow.
4. Custom UI respects asymmetric safe areas and the vertical bar edge.
5. Two-pane screens use `ArrangementView`, or explicit reserved-region code; never the hinge angle.
6. Scrolling content has been checked for crossing the fold.
7. State survives folding and unfolding, and Split View looks right with the app on the left and on the right.
8. Duo screenshots are uploaded.

---

## Decision tree

```
Is it a system container (NavigationStack/SplitView, TabView, UINavigationController,
UISplitViewController, UITabBarController)?
  YES → size classes + safe areas + toolbar item metadata. Done.

Hand-built bar / HUD / tab bar / full-bleed chrome?
  YES → reservedRegions + toolbarVerticalEdge. The system will not move it.

Two related panes that must stay clear of the fold?
  YES → ArrangementView (.split for H/VStack, .overlay for ZStack), outside nav and scroll containers.

Grid or list whose rows cross the fold when partially open?
  YES → division-aware spacing, or split into arranged panes.

Need live hinge angle for an effect?
  YES → onHingeChange / UIHingeInteraction.  NO → don't subscribe.

Tempted to check model, idiom, pixel size or bar edge to mean "Duo"?
  STOP. Use size classes, geometry and regions.
```

---

## API quick reference

The iOS version shown is the minimum iOS version. For every symbol the compiler was asked about, it was checked by compiling against the iOS 27.2 SDK [SDK]. The skill's `references/api-availability.md` lists the framework for each symbol and how its availability was checked. **Don't infer availability on other platforms from this column**; check each symbol's documentation and compile for each target.

### Toolbars and the vertical bar

| API | iOS | URL |
|---|---|---|
| `ToolbarItemPlacement.topBarPinnedTrailing` | 27.0 | https://developer.apple.com/documentation/swiftui/toolbaritemplacement/topbarpinnedtrailing |
| `ToolbarContent.visibilityPriority(_:)` / `ToolbarItemVisibilityPriority` | 27.0 | https://developer.apple.com/documentation/swiftui/toolbarcontent/visibilitypriority(_:) |
| `UIBarButtonItem.visibilityPriority` | 27.0 | https://developer.apple.com/documentation/uikit/uibarbuttonitem/visibilitypriority |
| `ToolbarOverflowMenu` | 27.0 | https://developer.apple.com/documentation/swiftui/toolbaroverflowmenu |
| `UINavigationItem.additionalOverflowItems` | 16.0 | https://developer.apple.com/documentation/uikit/uinavigationitem/additionaloverflowitems |
| `ToolbarContent.axisBehavior(_:)` | 27.1 | https://developer.apple.com/documentation/swiftui/toolbarcontent/axisbehavior(_:) |
| `UIBarButtonItem.axisBehavior` | 27.1 | https://developer.apple.com/documentation/uikit/uibarbuttonitem/axisbehavior-swift.property |
| `toolbarVerticalBehavior(_:)` | 27.1 | https://developer.apple.com/documentation/swiftui/view/toolbarverticalbehavior(_:) |
| `UIViewController.preferredVerticalBarBehavior` | 27.1 | https://developer.apple.com/documentation/uikit/uiviewcontroller/preferredverticalbarbehavior |
| `toolbarVerticalCompressionBehavior(_:)` | 27.1 | https://developer.apple.com/documentation/swiftui/view/toolbarverticalcompressionbehavior(_:) |
| `UINavigationItem.verticalBarCompressionBehavior` | 27.1 | https://developer.apple.com/documentation/uikit/uinavigationitem/verticalbarcompressionbehavior |
| `EnvironmentValues.toolbarVerticalEdge` | 27.1 | https://developer.apple.com/documentation/swiftui/environmentvalues/toolbarverticaledge |
| `UITraitCollection.verticalBarEdge` | 27.1 | https://developer.apple.com/documentation/uikit/uitraitcollection/verticalbaredge |
| `backgroundExtensionEffect()` / `UIBackgroundExtensionView` | 26.0 | https://developer.apple.com/documentation/swiftui/view/backgroundextensioneffect() |

### Presentation and sidebar

| API | iOS | URL |
|---|---|---|
| `presentationPlacement(_:)` / `UISheetPresentationController.preferredPlacement` | 27.0 | https://developer.apple.com/documentation/swiftui/view/presentationplacement(_:) |
| `defaultTabBarPlacement(_:)` | 27.0 | https://developer.apple.com/documentation/swiftui/view/defaulttabbarplacement(_:) |
| `UITabBarController.Sidebar.preferredPlacement` | 27.0 | https://developer.apple.com/documentation/uikit/uitabbarcontroller/sidebar-swift.class/preferredplacement |

### Arrangement views

| API | iOS | URL |
|---|---|---|
| `ArrangementView` / `arrangementViewStyle(_:)` | 27.1 | https://developer.apple.com/documentation/swiftui/arrangementview |
| Split and overlay tuning modifiers, `splitArrangementAxis` | 27.1 | https://developer.apple.com/documentation/swiftui/view-layout |
| `overlayArrangementZIndex` | 27.1 | https://developer.apple.com/documentation/swiftui/environmentvalues/overlayarrangementzindex |
| `UIArrangementViewController` | 27.1 | https://developer.apple.com/documentation/uikit/uiarrangementviewcontroller |

### Reserved regions

| API | iOS | URL |
|---|---|---|
| `ReservedRegion` / `GeometryProxy.reservedRegions(...)` | 27.1 | https://developer.apple.com/documentation/swiftui/reservedregion |
| `UIView.ReservedRegion` / `UIView.reservedRegions(kind:options:)` | 27.1 | https://developer.apple.com/documentation/uikit/uiview/reservedregion |

### Hinge

| API | iOS | URL |
|---|---|---|
| `onHingeChange(isEnabled:_:)` / `DeviceHinge` / `DeviceHingeContext` | 27.1 | https://developer.apple.com/documentation/swiftui/view/onhingechange(isenabled:_:) |
| `UIHingeInteraction` / `UIHinge` | 27.1 | https://developer.apple.com/documentation/uikit/uihingeinteraction |

### Scenes and cameras

| API | iOS | URL |
|---|---|---|
| `sceneAccessory(content:)` | 27.0 | https://developer.apple.com/documentation/swiftui/view/sceneaccessory(content:) |
| `CameraCaptureAccessory` | 27.1 | https://developer.apple.com/documentation/swiftui/cameracaptureaccessory |
| `UISceneAccessory.cameraCapture(sceneConfiguration:)` / `(sceneConfiguration:userInfo:)` | 27.1 | https://developer.apple.com/documentation/uikit/uisceneaccessory/cameracapture(sceneconfiguration:) |
| `AVCaptureDeviceDirectionCoordinator` (AVKit) | 27.1 (SDK header; also Mac Catalyst 27.1; unavailable on macOS, tvOS, visionOS, watchOS) | https://developer.apple.com/documentation/avkit/avcapturedevicedirectioncoordinator |
| `AVCaptureDevice.activePrimaryConstituent` (AVFoundation, optional) | 15.0 | https://developer.apple.com/documentation/avfoundation/avcapturedevice/activeprimaryconstituent |
| `UIWindowScene.effectiveGeometry` | 16.0 | https://developer.apple.com/documentation/uikit/uiwindowscene/effectivegeometry |

### Shapes and deprecations

| API | iOS | URL |
|---|---|---|
| `ConcentricRectangle` | 26.0 | https://developer.apple.com/documentation/swiftui/concentricrectangle |
| `UIScreen.main` (deprecated) | deprecated 26.0 | https://developer.apple.com/documentation/uikit/uiscreen/main |

---

## Sources

### Apple

- [HIG: Designing for iPhone Duo](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo)
- [Preparing your app for iPhone Duo](https://developer.apple.com/documentation/technologyoverviews/preparing-your-app-for-iphone-duo)
- [Three steps to make your app shine on iPhone Duo](https://developer.apple.com/iphone-duo/prepare/)
- [News, 5 Oct 2026: ships 23 Oct 2026; screenshots required from April 2027](https://developer.apple.com/news/?id=kkphp5qo)
- Tech Talks [111461](https://developer.apple.com/videos/play/tech-talks/111461/), [111462](https://developer.apple.com/videos/play/tech-talks/111462/), [111463](https://developer.apple.com/videos/play/tech-talks/111463/), [111464](https://developer.apple.com/videos/play/tech-talks/111464/), [111465](https://developer.apple.com/videos/play/tech-talks/111465/), [111466](https://developer.apple.com/videos/play/tech-talks/111466/)
- [Apple Developer Forums: iPhone Duo Group Lab summary](https://developer.apple.com/forums/thread/847644)
- [TN3192](https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key), [TN3208](https://developer.apple.com/documentation/technotes/tn3208-preparing-your-apps-launch-screen-to-meet-app-store-requirements), [TN3210](https://developer.apple.com/documentation/technotes/tn3210-optimizing-your-app-for-iphone-mirroring)

### Community

Cross-checked against Apple; tagged [COMMUNITY-RUNTIME] or [MEASURE] wherever used above.

- [SwiftLee: iPhone Duo Simulator](https://www.avanderlee.com/swiftui/iphone-duo-simulator/)
- [Sarunw: Size classes on iPhone Duo](https://sarunw.com/posts/size-classes-on-iphone-duo/)
- [Sarunw: Size classes inside ArrangementView](https://sarunw.com/posts/arrangementview-inner-size-classes/)
- [DevelopersIO: Vertical bar APIs](https://dev.classmethod.jp/en/articles/ios27-1-iphone-duo-vertical-bar/)
- [Swift with Majid: Adapting your app for iPhone Duo](https://swiftwithmajid.com/2026/10/14/adapting-your-app-for-iPhone-duo/)
- [Blake Crosley: worked example](https://blakecrosley.com/blog/prepare-your-app-for-iphone-duo)
- [Expo: Supporting iPhone Duo](https://expo.dev/blog/supporting-iphone-duo)
- [Fatbobman Weekly #153](https://fatbobman.com/en/weekly/issue-153/)
