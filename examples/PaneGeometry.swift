import CoreGraphics

/// Splits `bounds` into the usable panes on each side of a division (fold) region.
///
/// - `bounds` and `division` must be in the same coordinate space. Reserved-region
///   frames are in the coordinate space of the view you queried.
/// - The division is clamped to `bounds`. A division that misses `bounds`, or has
///   zero width or height (an inactive fold), leaves a single pane.
/// - A division taller than it is wide splits side by side; otherwise it stacks.
/// - Panes with no area are dropped, so the result has one or two rectangles.
func panes(in bounds: CGRect, division: CGRect?) -> [CGRect] {
    guard let division else { return [bounds] }
    let fold = division.intersection(bounds)
    guard !fold.isNull, fold.width > 0, fold.height > 0 else { return [bounds] }

    if fold.height >= fold.width {
        let leading = CGRect(x: bounds.minX, y: bounds.minY,
                             width: fold.minX - bounds.minX, height: bounds.height)
        let trailing = CGRect(x: fold.maxX, y: bounds.minY,
                              width: bounds.maxX - fold.maxX, height: bounds.height)
        return [leading, trailing].filter { $0.width > 0 }
    }
    let top = CGRect(x: bounds.minX, y: bounds.minY,
                     width: bounds.width, height: fold.minY - bounds.minY)
    let bottom = CGRect(x: bounds.minX, y: fold.maxY,
                        width: bounds.width, height: bounds.maxY - fold.maxY)
    return [top, bottom].filter { $0.height > 0 }
}
