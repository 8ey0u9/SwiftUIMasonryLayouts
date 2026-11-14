import XCTest
@testable import SwiftUIMasonryLayouts

@available(iOS 26.0, *)
final class MasonrySpacingTests: XCTestCase {
    func test_spacing_preserves_cross_axis_and_main_axis_values() {
        let spacing = MasonrySpacing(crossAxis: 16, mainAxis: 8)

        XCTAssertEqual(spacing.crossAxis, 16)
        XCTAssertEqual(spacing.mainAxis, 8)
    }

    func test_layout_exposes_legacy_spacing_as_both_spacing_values() {
        let layout = MasonryLayout(spacing: 12)

        XCTAssertEqual(layout.spacing, 12)
        XCTAssertEqual(layout.trackSpacing, 12)
        XCTAssertEqual(layout.itemSpacing, 12)
    }

    func test_layout_accepts_independent_spacing_values() {
        let layout = MasonryLayout(
            axis: .vertical,
            tracks: .fixed(2),
            spacing: MasonrySpacing(crossAxis: 16, mainAxis: 8)
        )

        XCTAssertEqual(layout.trackSpacing, 16)
        XCTAssertEqual(layout.itemSpacing, 8)
    }
}
