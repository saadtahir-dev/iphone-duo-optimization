import SwiftUI
import UIKit

// MARK: - SwiftUI: keep a custom top bar clear of a camera occlusion (iOS 27.1)
// Apple's pattern. Region frames are in this view's coordinate space and already
// include their margins, so don't add `margins` again.
@available(iOS 27.1, *)
struct CustomTopBarScreen: View {
    private let barHeight: CGFloat = 60

    var body: some View {
        GeometryReader { proxy in
            let barFrame = CGRect(x: 0, y: 0, width: proxy.size.width, height: barHeight)
            let topInset = proxy.reservedRegions(kind: .occlusion)
                .filter { $0.frame.intersects(barFrame) }
                .map(\.frame.maxY)
                .max() ?? 0

            Text("Custom bar")
                .frame(maxWidth: .infinity)
                .frame(height: barHeight)
                .padding(.top, topInset)
                .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

// MARK: - SwiftUI: stable layout decisions from inactive regions
// Include inactive regions only for decisions that must not jump when the fold
// becomes active (such as a column count). Check `kind`, `isActive` and whether the
// frame intersects the area you are laying out.
@available(iOS 27.1, *)
func hasFoldCrossing(_ area: CGRect, in proxy: GeometryProxy) -> Bool {
    proxy.reservedRegions(kind: .division, options: .includeInactive)
        .contains { $0.frame.intersects(area) }
}

// MARK: - UIKit: the same top bar (iOS 27.1)
// `updateConstraints` runs during layout, which is where reserved-region updates
// arrive.
@available(iOS 27.1, *)
final class ControlsView: UIView {
    let buttonBar = UIView()
    private let barHeight: CGFloat = 60
    private var topConstraint: NSLayoutConstraint!

    override init(frame: CGRect) {
        super.init(frame: frame)
        buttonBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(buttonBar)
        topConstraint = buttonBar.topAnchor.constraint(equalTo: topAnchor)
        NSLayoutConstraint.activate([
            topConstraint,
            buttonBar.heightAnchor.constraint(equalToConstant: barHeight),
            buttonBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            buttonBar.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func updateConstraints() {
        let barFrame = CGRect(x: 0, y: 0, width: bounds.width, height: barHeight)
        topConstraint.constant = reservedRegions(kind: .occlusion)
            .filter { $0.frame.intersects(barFrame) }
            .map(\.frame.maxY)
            .max() ?? 0
        super.updateConstraints()
    }
}
