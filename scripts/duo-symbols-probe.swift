// Compiled only by check-duo-symbols.sh. Each line uses one iPhone Duo-era symbol
// without an availability check, so the compiler reports each minimum iOS version.
import SwiftUI
import UIKit
import AVKit
@MainActor func probes(v: some View, p: GeometryProxy, uv: UIView, vc: UIViewController, item: UIBarButtonItem, nav: UINavigationItem, sheet: UISheetPresentationController, tab: UITabBarController, tc: UITraitCollection, e: EnvironmentValues) {
  _ = ArrangementView { Text("a") } secondary: { Text("b") }
  _ = v.arrangementViewStyle(.split)
  _ = v.splitArrangementLayoutRatio(0.5)
  _ = v.splitArrangementLayoutSize(minWidth: 1, idealWidth: 2, maxWidth: 3, minHeight: 1, idealHeight: 2, maxHeight: 3)
  _ = v.splitArrangementFixedLayoutSize(horizontal: true, vertical: false)
  _ = v.overlayArrangementEdge(.leading)
  _ = e.splitArrangementAxis
  _ = e.overlayArrangementZIndex
  _ = p.reservedRegions(kind: .division)
  _ = uv.reservedRegions(kind: .occlusion)
  _ = v.onHingeChange { _, _ in }
  _ = UIHingeInteraction { _, _ in }
  _ = v.toolbarVerticalBehavior(.disabled)
  _ = v.toolbarVerticalCompressionBehavior(.prefersToolbarItems)
  _ = e.toolbarVerticalEdge
  _ = tc.verticalBarEdge
  _ = vc.preferredVerticalBarBehavior
  _ = nav.verticalBarCompressionBehavior
  _ = item.axisBehavior
  _ = item.visibilityPriority
  _ = ToolbarItemPlacement.topBarPinnedTrailing
  _ = ToolbarOverflowMenu { Text("x") }
  _ = v.presentationPlacement(.leading)
  _ = sheet.preferredPlacement
  _ = v.defaultTabBarPlacement(.sidebar)
  _ = tab.sidebar.preferredPlacement
  _ = UIArrangementViewController()
  _ = UISceneAccessory.cameraCapture(sceneConfiguration: UISceneConfiguration())
  _ = v.backgroundExtensionEffect()
  _ = ConcentricRectangle()
}
@available(iOS 27.1, *) func tb() -> some ToolbarContent { ToolbarItem { Text("x") }.visibilityPriority(.high).axisBehavior(.verticalPreferred) }
