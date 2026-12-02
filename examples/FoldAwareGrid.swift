import SwiftUI

/// A two-column scrolling grid that keeps its columns on either side of a vertical
/// fold (book pose) when the device is partially open.
///
/// - Vertical fold: lays out two columns whose widths and gap come from
///   `panes(in:division:)`, so no cell straddles the fold.
/// - Horizontal fold (laptop pose) or no active fold: a normal two-column grid.
///   Scrolling rows pass under a horizontal fold no matter how the grid is spaced.
///   The HIG says continuously scrolling content shouldn't be displaced, so either
///   accept that or move the scroll view into one pane of an `ArrangementView`.
///
/// Engineering example built from documented APIs. Verify it in the iPhone Duo
/// simulator in every pose, including with the vertical bar on either side.
@available(iOS 27.1, *)
struct FoldAwareGrid<Item: Identifiable, Cell: View>: View {
    let items: [Item]
    @ViewBuilder let cell: (Item) -> Cell

    @State private var foldLayout = FoldLayout(content: .zero, division: nil)

    var body: some View {
        ScrollView {
            let split = panes(in: foldLayout.content, division: foldLayout.division)
            // Two panes that share a top edge sit side by side: a vertical fold.
            if split.count == 2, split[0].minY == split[1].minY {
                HStack(alignment: .top, spacing: split[1].minX - split[0].maxX) {
                    LazyVStack { ForEach(column(0)) { cell($0) } }
                        .frame(width: split[0].width)
                    LazyVStack { ForEach(column(1)) { cell($0) } }
                        .frame(width: split[1].width)
                }
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                    ForEach(items) { cell($0) }
                }
            }
        }
        // Measured on the scroll view itself, not its content, so the values don't
        // change while scrolling. Scroll content is inset by the horizontal safe
        // area, so the content rect starts at the leading inset.
        .onGeometryChange(for: FoldLayout.self) { proxy in
            let insets = proxy.safeAreaInsets
            let content = CGRect(x: insets.leading, y: 0,
                                 width: proxy.size.width - insets.leading - insets.trailing,
                                 height: proxy.size.height)
            return FoldLayout(content: content,
                              division: proxy.reservedRegions(kind: .division).first?.frame)
        } action: { foldLayout = $0 }
    }

    /// Items for one column, reading left to right then down.
    private func column(_ index: Int) -> [Item] {
        items.enumerated().filter { $0.offset % 2 == index }.map(\.element)
    }
}

private struct FoldLayout: Equatable, Sendable {
    var content: CGRect
    var division: CGRect?
}
