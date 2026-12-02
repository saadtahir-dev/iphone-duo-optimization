import CoreGraphics
import Testing

struct PaneGeometryTests {
    let bounds = CGRect(x: 0, y: 0, width: 800, height: 600)

    @Test func testPanes_noDivision_returnsBounds() {
        #expect(panes(in: bounds, division: nil) == [bounds])
    }

    @Test func testPanes_verticalDivision_splitsSideBySide() {
        let result = panes(in: bounds, division: CGRect(x: 390, y: 0, width: 20, height: 600))
        #expect(result == [CGRect(x: 0, y: 0, width: 390, height: 600),
                           CGRect(x: 410, y: 0, width: 390, height: 600)])
    }

    @Test func testPanes_horizontalDivision_stacks() {
        let result = panes(in: bounds, division: CGRect(x: 0, y: 290, width: 800, height: 20))
        #expect(result == [CGRect(x: 0, y: 0, width: 800, height: 290),
                           CGRect(x: 0, y: 310, width: 800, height: 290)])
    }

    @Test func testPanes_nonZeroOrigin_keepsOrigin() {
        let inset = CGRect(x: 84, y: 20, width: 700, height: 500)
        let result = panes(in: inset, division: CGRect(x: 400, y: 0, width: 20, height: 600))
        #expect(result == [CGRect(x: 84, y: 20, width: 316, height: 500),
                           CGRect(x: 420, y: 20, width: 364, height: 500)])
    }

    @Test func testPanes_divisionOutsideBounds_returnsBounds() {
        #expect(panes(in: bounds, division: CGRect(x: 900, y: 0, width: 20, height: 600)) == [bounds])
    }

    @Test func testPanes_zeroWidthInactiveDivision_returnsBounds() {
        #expect(panes(in: bounds, division: CGRect(x: 400, y: 0, width: 0, height: 600)) == [bounds])
    }

    @Test func testPanes_divisionAtEdge_dropsEmptyPane() {
        let result = panes(in: bounds, division: CGRect(x: 0, y: 0, width: 20, height: 600))
        #expect(result == [CGRect(x: 20, y: 0, width: 780, height: 600)])
    }

    @Test func testPanes_asymmetricDivision_respectsPosition() {
        let result = panes(in: bounds, division: CGRect(x: 250, y: 0, width: 40, height: 600))
        #expect(result.map(\.width) == [250, 510])
    }
}
