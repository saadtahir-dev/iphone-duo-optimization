# API availability manifest

Checked on 2 December 2026.

## How availability was checked

| Column value | What it means |
|---|---|
| **SDK** | The minimum iOS version reported by the compiler against the Xcode 27.2 / iOS 27.2 SDK. The probe uses each symbol at deployment target 18.0, and `scripts/check-duo-symbols.sh` reproduces it. |
| **Header** | Read from the SDK's Objective-C header. |
| **DOC** | Taken from the symbol's Apple documentation page and not compiled. |

**Beta status.** On 2 December 2026, Apple's documentation data did not mark any of these symbols as beta. That can change between releases, so check again when you upgrade Xcode.

**Other platforms.** The iOS column says nothing about other platforms. The last column comes from each symbol's documentation page or header. Before you use a symbol in a target, compile it for that target.

**Rule for agents:** run `scripts/check-duo-symbols.sh` against the SDK that is actually installed. If it disagrees with this table, the script wins.

## Toolbars and the vertical bar

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `ToolbarItemPlacement.topBarPinnedTrailing` | SwiftUI | 27.0 | SDK | iPadOS, Mac Catalyst, visionOS 27.0 | https://developer.apple.com/documentation/swiftui/toolbaritemplacement/topbarpinnedtrailing |
| `ToolbarContent.visibilityPriority(_:)`, `ToolbarItemVisibilityPriority` | SwiftUI | 27.0 | SDK | macOS 26.1; tvOS, watchOS, visionOS 27.0 | https://developer.apple.com/documentation/swiftui/toolbarcontent/visibilitypriority(_:) |
| `ToolbarOverflowMenu` | SwiftUI | 27.0 | SDK | iPadOS, Mac Catalyst, visionOS 27.0 | https://developer.apple.com/documentation/swiftui/toolbaroverflowmenu |
| `ToolbarContent.axisBehavior(_:)`, `ToolbarItemAxisBehavior` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/toolbarcontent/axisbehavior(_:) |
| `View.toolbarVerticalBehavior(_:)`, `ToolbarVerticalBehavior` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/view/toolbarverticalbehavior(_:) |
| `View.toolbarVerticalCompressionBehavior(_:)`, `ToolbarVerticalCompressionBehavior` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/view/toolbarverticalcompressionbehavior(_:) |
| `EnvironmentValues.toolbarVerticalEdge` (`HorizontalEdge?`) | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/environmentvalues/toolbarverticaledge |
| `View.backgroundExtensionEffect()` | SwiftUI | 26.0 | SDK | all 26.0 | https://developer.apple.com/documentation/swiftui/view/backgroundextensioneffect() |
| `UIBarButtonItem.visibilityPriority`, `UIBarButtonItemVisibilityPriority` | UIKit | 27.0 | SDK | Mac Catalyst, tvOS, visionOS 27.0 | https://developer.apple.com/documentation/uikit/uibarbuttonitem/visibilitypriority |
| `UIBarButtonItem.axisBehavior`, `UIBarButtonItem.AxisBehavior` | UIKit | 27.1 | SDK | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uibarbuttonitem/axisbehavior-swift.property |
| `UIViewController.preferredVerticalBarBehavior`, `UIVerticalBarBehavior` | UIKit | 27.1 | SDK | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uiviewcontroller/preferredverticalbarbehavior |
| `UINavigationItem.verticalBarCompressionBehavior`, `UIVerticalBarCompressionBehavior` | UIKit | 27.1 | SDK | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uinavigationitem/verticalbarcompressionbehavior |
| `UITraitCollection.verticalBarEdge`, `UIVerticalBarEdge` | UIKit | 27.1 | SDK | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uitraitcollection/verticalbaredge |
| `UIBackgroundExtensionView` | UIKit | 26.0 | DOC | Mac Catalyst, tvOS, visionOS 26.0 | https://developer.apple.com/documentation/uikit/uibackgroundextensionview |
| `UINavigationItem.pinnedTrailingGroup`, `leadingItemGroups`, `additionalOverflowItems` | UIKit | 16.0 | DOC | Mac Catalyst 16.0, visionOS 1.0 | https://developer.apple.com/documentation/uikit/uinavigationitem |

## Presentation and sidebar

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `View.presentationPlacement(_:)`, `PresentationPlacement` | SwiftUI | 27.0 | SDK | all 27.0 | https://developer.apple.com/documentation/swiftui/view/presentationplacement(_:) |
| `UISheetPresentationController.preferredPlacement` | UIKit | 27.0 | SDK | Mac Catalyst, visionOS 27.0 | https://developer.apple.com/documentation/uikit/uisheetpresentationcontroller/preferredplacement |
| `View.defaultTabBarPlacement(_:)` | SwiftUI | 27.0 | SDK | all 27.0 | https://developer.apple.com/documentation/swiftui/view/defaulttabbarplacement(_:) |
| `UITabBarController.Sidebar.preferredPlacement` | UIKit | 27.0 | SDK | Mac Catalyst, visionOS 27.0 | https://developer.apple.com/documentation/uikit/uitabbarcontroller/sidebar-swift.class/preferredplacement |

## Arrangement views

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `ArrangementView`, `View.arrangementViewStyle(_:)`, `.split`, `.overlay`, `.axes(_:)` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/arrangementview |
| `splitArrangementLayoutRatio(_:)`, `splitArrangementLayoutRatio(minHorizontal:…)` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/view-layout |
| `splitArrangementLayoutSize(minWidth:…)`, `splitArrangementFixedLayoutSize(horizontal:vertical:)` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/view-layout |
| `overlayArrangementEdge(_:)` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/view/overlayarrangementedge(_:) |
| `EnvironmentValues.splitArrangementAxis` (`Axis?`) | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/environmentvalues/splitarrangementaxis |
| `EnvironmentValues.overlayArrangementZIndex` (`Int`) | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/environmentvalues/overlayarrangementzindex |
| `UIArrangementViewController`, `UISplitArrangement`, `UIOverlayArrangement` | UIKit | 27.1 | SDK | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uiarrangementviewcontroller |

## Reserved regions

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `GeometryProxy.reservedRegions(kind:options:layoutDirectionBehavior:)`, `ReservedRegion` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/reservedregion |
| `UIView.reservedRegions(kind:options:)`, `UIView.ReservedRegion` | UIKit | 27.1 | SDK | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uiview/reservedregion |

## Hinge

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `View.onHingeChange(isEnabled:_:)`, `DeviceHinge`, `DeviceHingeContext` | SwiftUI | 27.1 | SDK | all 27.1 | https://developer.apple.com/documentation/swiftui/view/onhingechange(isenabled:_:) |
| `UIHingeInteraction`, `UIHinge` (`angle` is a `CGFloat` in radians) | UIKit | 27.1 | SDK + Header | Mac Catalyst, tvOS, visionOS 27.1 | https://developer.apple.com/documentation/uikit/uihingeinteraction |

## Scenes and camera

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `View.sceneAccessory(content:)` | SwiftUI | 27.0 | DOC (compiled under a 27.1 check) | iPadOS 27.0 | https://developer.apple.com/documentation/swiftui/view/sceneaccessory(content:) |
| `CameraCaptureAccessory` | SwiftUI | 27.1 | DOC (compiled under a 27.1 check) | iPadOS 27.1; unavailable on tvOS, watchOS, visionOS | https://developer.apple.com/documentation/swiftui/cameracaptureaccessory |
| `UISceneAccessory` | UIKit | 27.0 | SDK | see the header | https://developer.apple.com/documentation/uikit/uisceneaccessory |
| `UISceneAccessory.cameraCapture(sceneConfiguration:)`, `cameraCapture(sceneConfiguration:userInfo:)` | UIKit | 27.1 | SDK + Header | unavailable on Mac Catalyst, tvOS, visionOS, watchOS | https://developer.apple.com/documentation/uikit/uisceneaccessory/cameracapture(sceneconfiguration:) |
| `AVCaptureDeviceDirectionCoordinator`, `AVCaptureDeviceDirectionMap` | **AVKit** | 27.1 | Header | Mac Catalyst 27.1; unavailable on macOS, tvOS, visionOS, watchOS | https://developer.apple.com/documentation/avkit/avcapturedevicedirectioncoordinator |
| `AVCaptureDevice.activePrimaryConstituent` (optional) | **AVFoundation** | 15.0 | Header | macOS 12, tvOS 17; unavailable on visionOS, watchOS | https://developer.apple.com/documentation/avfoundation/avcapturedevice/activeprimaryconstituent |
| `UIWindowScene.effectiveGeometry` | UIKit | 16.0 | DOC | Mac Catalyst 16, tvOS 16, visionOS 1 | https://developer.apple.com/documentation/uikit/uiwindowscene/effectivegeometry |

## Shapes and deprecations

| Symbol | Framework | iOS | How checked | Other platforms | Documentation |
|---|---|---|---|---|---|
| `ConcentricRectangle` | SwiftUI | 26.0 | SDK | all 26.0 | https://developer.apple.com/documentation/swiftui/concentricrectangle |
| `UIScreen.main` | UIKit | deprecated in 26.0 | DOC | deprecated on all platforms in 26.0 | https://developer.apple.com/documentation/uikit/uiscreen/main |
