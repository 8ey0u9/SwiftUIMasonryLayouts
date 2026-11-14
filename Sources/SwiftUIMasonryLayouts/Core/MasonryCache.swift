import CoreGraphics
import SwiftUI

@available(iOS 26.0, *)
internal struct MasonryLayoutCacheKey: Equatable {
    let axis: Axis
    let crossAxisLength: CGFloat
    let tracks: MasonryTracks
    let spacing: CGFloat
    let itemSpacing: CGFloat
    let placement: MasonryPlacement
    let layoutDirection: LayoutDirection
    let subviewCount: Int
    let measurementSignature: [CGSize]

    init(
        axis: Axis,
        crossAxisLength: CGFloat,
        tracks: MasonryTracks,
        spacing: CGFloat,
        itemSpacing: CGFloat? = nil,
        placement: MasonryPlacement,
        layoutDirection: LayoutDirection = .leftToRight,
        subviewCount: Int,
        measurementSignature: [CGSize] = []
    ) {
        self.axis = axis
        self.crossAxisLength = MasonryValidation.normalizedLayoutLength(crossAxisLength)
        self.tracks = tracks
        self.spacing = spacing
        self.itemSpacing = itemSpacing ?? spacing
        self.placement = placement
        self.layoutDirection = layoutDirection
        self.subviewCount = subviewCount
        self.measurementSignature = measurementSignature
    }
}

@available(iOS 26.0, *)
internal struct MasonryLayoutCache {
    private var key: MasonryLayoutCacheKey?
    private var cachedResult: MasonryLayoutResult?
    private var measuredAxis: Axis?
    private var measuredTrackSize: CGFloat?
    private var measuredSubviewCount: Int?
    private var measuredItemSizes: [CGSize]?
    private var fallbackSize: CGSize?
    private var fallbackSubviewCount: Int?
    private var cachedSubviews: LayoutSubviews?

    mutating func invalidate() {
        key = nil
        cachedResult = nil
        measuredAxis = nil
        measuredTrackSize = nil
        measuredSubviewCount = nil
        measuredItemSizes = nil
        fallbackSize = nil
        fallbackSubviewCount = nil
        cachedSubviews = nil
    }

    mutating func prepare(for subviews: LayoutSubviews) {
        guard cachedSubviews != subviews else { return }

        invalidate()
        cachedSubviews = subviews
    }

    mutating func store(_ result: MasonryLayoutResult, for key: MasonryLayoutCacheKey) {
        self.key = key
        self.cachedResult = result
    }

    func result(for key: MasonryLayoutCacheKey) -> MasonryLayoutResult? {
        guard self.key == key else { return nil }
        return cachedResult
    }

    mutating func storeMeasurements(
        _ itemSizes: [CGSize],
        axis: Axis,
        trackSize: CGFloat
    ) {
        measuredAxis = axis
        measuredTrackSize = MasonryValidation.normalizedLayoutLength(trackSize)
        measuredSubviewCount = itemSizes.count
        measuredItemSizes = itemSizes
    }

    func measurements(
        axis: Axis,
        trackSize: CGFloat,
        subviewCount: Int
    ) -> [CGSize]? {
        guard measuredAxis == axis,
              measuredTrackSize == MasonryValidation.normalizedLayoutLength(trackSize),
              measuredSubviewCount == subviewCount,
              measuredItemSizes?.count == subviewCount else {
            return nil
        }

        return measuredItemSizes
    }

    mutating func storeFallbackSize(_ size: CGSize, subviewCount: Int) {
        fallbackSize = size
        fallbackSubviewCount = subviewCount
    }

    func fallbackSize(forSubviewCount subviewCount: Int) -> CGSize? {
        guard fallbackSubviewCount == subviewCount else { return nil }
        return fallbackSize
    }
}
