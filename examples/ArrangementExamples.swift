import SwiftUI
import UIKit

// MARK: - SwiftUI split arrangement (iOS 27.1)
// No axis restriction: the system splits side by side when the container is wider
// than tall, and stacks when it is taller than wide, so both panes stay visible in
// every orientation.
@available(iOS 27.1, *)
struct PlayerScreen: View {
    var body: some View {
        NavigationStack {
            ArrangementView {
                // The extra VStack keeps size-class readers off the pane's top view
                // ([COMMUNITY-RUNTIME] iOS 27.1 pane size-class issue).
                VStack { PlayerView() }
                    .splitArrangementLayoutRatio(0.6)
            } secondary: {
                VStack { UpNextView() }
            }
            .arrangementViewStyle(.split)
        }
    }
}

// MARK: - Restricting the axis (product decision)
// `.split.axes(.horizontal)` forbids stacking. Where the container is taller than
// wide (for example, the inner display in portrait), the arrangement cannot split
// and shows only the primary view. Use this only when the product accepts that the
// secondary view is hidden in that case, and give people another way to reach it.
@available(iOS 27.1, *)
struct SideBySideOnlyScreen: View {
    @State private var showsUpNext = false

    var body: some View {
        NavigationStack {
            ArrangementView {
                VStack { PlayerView() }
            } secondary: {
                VStack { UpNextView() }
            }
            .arrangementViewStyle(.split.axes(.horizontal))
            .toolbar {
                Button("Up Next", systemImage: "list.bullet") { showsUpNext = true }
            }
            .sheet(isPresented: $showsUpNext) { UpNextView() }
        }
    }
}

// MARK: - Overlay arrangement and z-index
@available(iOS 27.1, *)
struct ReaderScreen: View {
    var body: some View {
        ArrangementView {
            VStack { ReaderControls() }
                .overlayArrangementEdge(.trailing)
        } secondary: {
            VStack { ArticleView() }
        }
        .arrangementViewStyle(.overlay)
    }
}

@available(iOS 27.1, *)
struct ReaderControls: View {
    @Environment(\.overlayArrangementZIndex) private var zIndex: Int

    var body: some View {
        // Collapse when the controls are layered above the content.
        Text(zIndex > 0 ? "Collapsed" : "Expanded")
    }
}

// MARK: - Adapting inside a pane
@available(iOS 27.1, *)
struct TrackDetails: View {
    @Environment(\.splitArrangementAxis) private var axis

    var body: some View {
        let layout: AnyLayout = axis == .horizontal
            ? AnyLayout(VStackLayout())
            : AnyLayout(HStackLayout())
        layout {
            Image(systemName: "music.note")
            Text("Track title")
        }
    }
}

// MARK: - Fallback below iOS 27.1
struct PlayerLayout: View {
    var body: some View {
        if #available(iOS 27.1, *) {
            ArrangementView {
                VStack { PlayerView() }
            } secondary: {
                VStack { UpNextView() }
            }
            .arrangementViewStyle(.split)
        } else {
            ViewThatFits {
                HStack { PlayerView(); UpNextView() }
                PlayerView()
            }
        }
    }
}

// MARK: - UIKit (iOS 27.1)
@available(iOS 27.1, *)
@MainActor
func makePlayerController(player: UIViewController, upNext: UIViewController) -> UINavigationController {
    let arrangement = UIArrangementViewController()
    arrangement.setViewController(player, for: .primary)
    arrangement.setViewController(upNext, for: .secondary)
    arrangement.updateArrangement(.split)
    return UINavigationController(rootViewController: arrangement)
}

@available(iOS 27.1, *)
@MainActor
func isPrimaryLayeredAbove(in arrangement: UIArrangementViewController) -> Bool {
    (arrangement.state(for: .primary)?.zIndex ?? 0) > 0
}
