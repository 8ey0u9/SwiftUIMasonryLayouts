import CoreGraphics
import SwiftUI

@available(iOS 26.0, *)
internal struct MasonryMetrics: Equatable {
    let containerSize: CGSize
    let axis: Axis
    let spacing: CGFloat
    let itemSpacing: CGFloat
    let trackCount: Int
    let trackSize: CGFloat

    init(
        containerSize: CGSize,
        axis: Axis,
        tracks: MasonryTracks,
        spacing: CGFloat,
        itemSpacing: CGFloat? = nil,
        itemCount: Int? = nil
    ) {
        let safeWidth = MasonryValidation.normalizedLayoutLength(containerSize.width)
        let safeHeight = MasonryValidation.normalizedLayoutLength(containerSize.height)

        self.containerSize = CGSize(width: safeWidth, height: safeHeight)
        self.axis = axis
        self.spacing = MasonryValidation.normalizedSpacing(spacing)
        self.itemSpacing = MasonryValidation.normalizedSpacing(itemSpacing ?? spacing)

        let availableCrossAxis = axis == .vertical ? safeWidth : safeHeight

        switch tracks {
        case .fixed(let count):
            let requestedTrackCount = MasonryValidation.normalizedFixedTrackCount(count)
            self.trackCount = Self.effectiveTrackCount(
                requestedTrackCount: requestedTrackCount,
                itemCount: itemCount
            )
        case .adaptive(min: let minimum):
            let normalizedMinimum = MasonryValidation.normalizedAdaptiveMinimum(minimum)
            let rawTrackCount = Self.stableAdaptiveTrackCountRatio(
                availableCrossAxis: availableCrossAxis,
                minimum: normalizedMinimum,
                spacing: self.spacing
            )

            let requestedTrackCount: Int
            if !rawTrackCount.isFinite {
                requestedTrackCount = MasonryValidation.maximumTrackCount
            } else {
                let truncatedTrackCount = rawTrackCount >= CGFloat(Int.max)
                    ? MasonryValidation.maximumTrackCount
                    : Int(rawTrackCount)
                requestedTrackCount = MasonryValidation.normalizedTrackCount(truncatedTrackCount)
            }
            self.trackCount = Self.effectiveTrackCount(
                requestedTrackCount: requestedTrackCount,
                itemCount: itemCount
            )
        }

        let totalSpacing = MasonryValidation.finiteMultiply(
            CGFloat(max(0, trackCount - 1)),
            self.spacing
        )
        let remainingCrossAxis = MasonryValidation.finiteSubtract(availableCrossAxis, totalSpacing)
        let resolvedTrackSize = remainingCrossAxis / CGFloat(trackCount)
        self.trackSize = resolvedTrackSize.isFinite
            ? MasonryValidation.normalizedLayoutLength(resolvedTrackSize)
            : MasonryValidation.maximumLayoutLength
    }

    private static func effectiveTrackCount(
        requestedTrackCount: Int,
        itemCount: Int?
    ) -> Int {
        guard let itemCount else { return requestedTrackCount }
        return min(requestedTrackCount, max(1, itemCount))
    }

    private static func stableAdaptiveTrackCountRatio(
        availableCrossAxis: CGFloat,
        minimum: CGFloat,
        spacing: CGFloat
    ) -> CGFloat {
        let numeratorScale = max(availableCrossAxis, spacing)
        let denominatorScale = max(minimum, spacing)

        guard numeratorScale.isFinite, numeratorScale > 0 else {
            return 1
        }

        guard denominatorScale.isFinite, denominatorScale > 0 else {
            return 1
        }

        let numeratorNormalized = availableCrossAxis / numeratorScale + spacing / numeratorScale
        let denominatorNormalized = minimum / denominatorScale + spacing / denominatorScale

        guard denominatorNormalized > 0 else { return 1 }

        let scaleRatio = numeratorScale / denominatorScale
        let normalizedRatio = numeratorNormalized / denominatorNormalized

        return scaleRatio * normalizedRatio
    }
}
