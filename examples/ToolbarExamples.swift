import SwiftUI
import UIKit

// MARK: - SwiftUI toolbar prepared for the vertical bar
// Availability: topBarPinnedTrailing, visibilityPriority and ToolbarOverflowMenu are
// iOS 27.0. axisBehavior is iOS 27.1.
@available(iOS 27.1, *)
struct MailboxScreen: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List { Text("Message") }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close", systemImage: "xmark") { dismiss() }
                    }
                    ToolbarItem(placement: .topBarPinnedTrailing) {
                        Button("Done", systemImage: "checkmark") {}
                    }
                    ToolbarItem {
                        Button("Compose", systemImage: "square.and.pencil") {}
                    }
                    .visibilityPriority(.high)
                    ToolbarItem {
                        // A custom view that fits the bar's fixed width.
                        Image(systemName: "person.crop.circle")
                            .accessibilityLabel("Profile")
                    }
                    .axisBehavior(.verticalPreferred)
                    ToolbarOverflowMenu {
                        Button("Scan", systemImage: "doc.viewfinder") {}
                    }
                }
        }
    }
}

// MARK: - SwiftUI: keep floating custom UI away from the vertical bar
// `toolbarVerticalEdge` is the system's preferred edge for the vertical bar, or nil
// when there is none. It is not a device check.
@available(iOS 27.1, *)
struct FloatingPaletteHost: View {
    @Environment(\.toolbarVerticalEdge) private var barEdge

    var body: some View {
        Image(systemName: "paintpalette")
            .frame(maxWidth: .infinity, alignment: barEdge == .trailing ? .leading : .trailing)
    }
}

// MARK: - UIKit toolbar prepared for the vertical bar (iOS 27.1)
@available(iOS 27.1, *)
final class InboxViewController: UIViewController {
    private let palette = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        let close = UIBarButtonItem(systemItem: .close)
        let done = UIBarButtonItem(systemItem: .done)
        let compose = UIBarButtonItem(title: "Compose",
                                      image: UIImage(systemName: "square.and.pencil"),
                                      primaryAction: nil)
        compose.visibilityPriority = .high
        compose.axisBehavior = .verticalPreferred

        navigationItem.leftItemsSupplementBackButton = false
        navigationItem.leadingItemGroups = [UIBarButtonItemGroup(barButtonItems: [close], representativeItem: nil)]
        navigationItem.pinnedTrailingGroup = UIBarButtonItemGroup(barButtonItems: [done], representativeItem: nil)
        // Compression is a product decision; see the guide before choosing.
        navigationItem.verticalBarCompressionBehavior = .prefersBarItems
        toolbarItems = [compose]
        view.addSubview(palette)
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // Automatic trait tracking re-runs this method when verticalBarEdge changes.
        let width: CGFloat = 44
        let x: CGFloat = switch traitCollection.verticalBarEdge {
        case .trailing: view.safeAreaInsets.left
        default: view.bounds.width - view.safeAreaInsets.right - width
        }
        palette.frame = CGRect(x: x, y: view.safeAreaInsets.top, width: width, height: width)
    }
}

// MARK: - Opting out (Calculator-style screens, sheets with a single button)
@available(iOS 27.1, *)
final class CalculatorViewController: UIViewController {
    override var preferredVerticalBarBehavior: UIVerticalBarBehavior { .disabled }
}

@available(iOS 27.1, *)
struct SingleButtonSheet: View {
    var body: some View {
        NavigationStack {
            Text("Details")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close", systemImage: "xmark") {}
                    }
                }
                .toolbarVerticalBehavior(.disabled)
        }
    }
}
