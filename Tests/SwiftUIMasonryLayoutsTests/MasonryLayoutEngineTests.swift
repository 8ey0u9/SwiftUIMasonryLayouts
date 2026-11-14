import XCTest
@testable import SwiftUIMasonryLayouts

@available(iOS 26.0, *)
final class MasonryLayoutEngineTests: XCTestCase {
    func test_shortest_first_places_next_item_in_shortest_track() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 210, height: 600),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 100, height: 300),
                CGSize(width: 100, height: 100),
                CGSize(width: 100, height: 100)
            ],
            metrics: metrics,
            placement: .shortestFirst
        )

        XCTAssertEqual(result.frames[2].origin.x, 110)
        XCTAssertEqual(result.frames[2].origin.y, 110)
    }

    func test_fixed_two_column_layout_keeps_single_item_at_one_column_width() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 320, height: 600),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: 8
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [CGSize(width: metrics.trackSize, height: 120)],
            metrics: metrics,
            placement: .shortestFirst
        )

        XCTAssertEqual(metrics.trackCount, 2)
        XCTAssertEqual(metrics.trackSize, 156)
        XCTAssertEqual(result.frames.count, 1)
        XCTAssertEqual(result.frames[0].width, 156)
        XCTAssertEqual(result.contentSize.width, 320)
    }

    func test_right_to_left_vertical_layout_mirrors_track_positions() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 210, height: 600),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 100, height: 300),
                CGSize(width: 100, height: 100)
            ],
            metrics: metrics,
            placement: .sequential,
            layoutDirection: .rightToLeft
        )

        XCTAssertEqual(result.frames[0].origin.x, 110)
        XCTAssertEqual(result.frames[1].origin.x, 0)
    }

    func test_sequential_places_items_by_index() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 210, height: 600),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 100, height: 300),
                CGSize(width: 100, height: 100),
                CGSize(width: 100, height: 100)
            ],
            metrics: metrics,
            placement: .sequential
        )

        XCTAssertEqual(result.frames[2].origin.x, 0)
        XCTAssertEqual(result.frames[2].origin.y, 310)
    }

    func test_vertical_content_size_matches_tallest_track() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 210, height: 600),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 100, height: 100),
                CGSize(width: 100, height: 200),
                CGSize(width: 100, height: 150)
            ],
            metrics: metrics,
            placement: .shortestFirst
        )

        XCTAssertEqual(result.contentSize.width, 210)
        XCTAssertEqual(result.contentSize.height, 260)
    }

    func test_track_spacing_and_item_spacing_are_independent() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 210, height: 600),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: 10,
            itemSpacing: 20
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 100, height: 100),
                CGSize(width: 100, height: 100),
                CGSize(width: 100, height: 100)
            ],
            metrics: metrics,
            placement: .sequential
        )

        XCTAssertEqual(result.frames[2].origin.y, 120)
        XCTAssertEqual(result.contentSize.width, 210)
        XCTAssertEqual(result.contentSize.height, 220)
    }

    func test_horizontal_layout_uses_rows() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 600, height: 210),
            axis: .horizontal,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 120, height: 100),
                CGSize(width: 80, height: 100)
            ],
            metrics: metrics,
            placement: .sequential
        )

        XCTAssertEqual(result.frames[0].origin.y, 0)
        XCTAssertEqual(result.frames[1].origin.y, 110)
        XCTAssertEqual(result.frames[0].height, 100)
        XCTAssertEqual(result.frames[1].height, 100)
    }

    func test_horizontal_sequential_content_size_removes_trailing_spacing() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 600, height: 210),
            axis: .horizontal,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 120, height: 100),
                CGSize(width: 80, height: 100),
                CGSize(width: 100, height: 100)
            ],
            metrics: metrics,
            placement: .sequential
        )

        XCTAssertEqual(result.contentSize.width, 230)
        XCTAssertEqual(result.contentSize.height, 210)
    }

    func test_horizontal_shortest_first_places_next_item_in_shortest_row() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 600, height: 210),
            axis: .horizontal,
            tracks: .fixed(2),
            spacing: 10
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(width: 120, height: 100),
                CGSize(width: 80, height: 100),
                CGSize(width: 100, height: 100)
            ],
            metrics: metrics,
            placement: .shortestFirst
        )

        XCTAssertEqual(result.frames[2].origin.y, 110)
        XCTAssertEqual(result.frames[2].origin.x, 90)
        XCTAssertEqual(result.contentSize.width, 190)
        XCTAssertEqual(result.contentSize.height, 210)
    }

    func test_extreme_track_count_does_not_require_one_offset_per_unused_track() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 320, height: 480),
            axis: .vertical,
            tracks: .fixed(Int.max),
            spacing: 8
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [CGSize(width: 0, height: 120)],
            metrics: metrics,
            placement: .shortestFirst
        )

        XCTAssertEqual(result.frames.count, 1)
        XCTAssertTrue(result.frames.allSatisfy { $0.origin.x.isFinite && $0.origin.y.isFinite })
        XCTAssertTrue(result.contentSize.width.isFinite)
        XCTAssertTrue(result.contentSize.height.isFinite)
    }

    func test_extreme_item_sizes_produce_finite_geometry() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 320, height: 480),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: CGFloat.greatestFiniteMagnitude
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [
                CGSize(
                    width: CGFloat.greatestFiniteMagnitude,
                    height: CGFloat.greatestFiniteMagnitude
                ),
                CGSize(
                    width: CGFloat.greatestFiniteMagnitude,
                    height: CGFloat.greatestFiniteMagnitude
                )
            ],
            metrics: metrics,
            placement: .sequential
        )

        XCTAssertTrue(result.frames.allSatisfy { frame in
            frame.origin.x.isFinite &&
            frame.origin.y.isFinite &&
            frame.width.isFinite &&
            frame.height.isFinite
        })
        XCTAssertTrue(result.contentSize.width.isFinite)
        XCTAssertTrue(result.contentSize.height.isFinite)
        XCTAssertLessThanOrEqual(
            result.contentSize.width,
            MasonryValidation.maximumLayoutLength
        )
        XCTAssertLessThanOrEqual(
            result.contentSize.height,
            MasonryValidation.maximumLayoutLength
        )
    }

    func test_first_track_origin_stays_zero_when_track_stride_overflows() {
        let metrics = MasonryMetrics(
            containerSize: CGSize(width: 320, height: 480),
            axis: .vertical,
            tracks: .fixed(2),
            spacing: .greatestFiniteMagnitude
        )

        let result = MasonryLayoutEngine.layout(
            itemSizes: [CGSize(width: 0, height: 10)],
            metrics: metrics,
            placement: .sequential
        )

        XCTAssertEqual(result.frames[0].origin.x, 0)
        XCTAssertTrue(result.frames[0].origin.x.isFinite)
    }
}
