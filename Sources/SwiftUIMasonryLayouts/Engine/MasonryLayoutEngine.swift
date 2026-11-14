import CoreGraphics
import SwiftUI

@available(iOS 26.0, *)
internal enum MasonryLayoutEngine {
    static func layout(
        itemSizes: [CGSize],
        metrics: MasonryMetrics,
        placement: MasonryPlacement,
        layoutDirection: LayoutDirection = .leftToRight
    ) -> MasonryLayoutResult {
        guard metrics.trackCount > 0, !itemSizes.isEmpty else {
            return .empty
        }

        // Tracks that cannot receive an item do not need an offset entry. This
        // keeps the engine bounded even when a caller requests many tracks
        // for a small number of subviews.
        let activeTrackCount = min(metrics.trackCount, itemSizes.count)
        var offsets = Array(repeating: CGFloat.zero, count: activeTrackCount)
        var frames: [CGRect] = []
        frames.reserveCapacity(itemSizes.count)
        let trackStride = MasonryValidation.finiteAdd(metrics.trackSize, metrics.spacing)
        let contentCrossAxisLength = MasonryValidation.finiteAdd(
            MasonryValidation.finiteMultiply(CGFloat(metrics.trackCount), metrics.trackSize),
            MasonryValidation.finiteMultiply(
                CGFloat(max(0, metrics.trackCount - 1)),
                metrics.spacing
            )
        )
        var shortestTrackHeap = TrackHeap(offsets: offsets)

        for (index, itemSize) in itemSizes.enumerated() {
            let trackIndex: Int
            switch placement {
            case .shortestFirst:
                trackIndex = shortestTrackHeap.removeMin()
            case .sequential:
                trackIndex = index % max(1, offsets.count)
            }

            switch metrics.axis {
            case .vertical:
                let leadingOffset = MasonryValidation.finiteMultiply(CGFloat(trackIndex), trackStride)
                let x: CGFloat
                switch layoutDirection {
                case .leftToRight:
                    x = leadingOffset
                case .rightToLeft:
                    x = MasonryValidation.finiteSubtract(
                        MasonryValidation.finiteSubtract(
                            contentCrossAxisLength,
                            metrics.trackSize
                        ),
                        leadingOffset
                    )
                @unknown default:
                    x = leadingOffset
                }
                let frame = CGRect(
                    x: x,
                    y: offsets[trackIndex],
                    width: metrics.trackSize,
                    height: MasonryValidation.normalizedLayoutLength(itemSize.height)
                )
                frames.append(frame)
                offsets[trackIndex] = MasonryValidation.finiteAdd(
                    MasonryValidation.finiteAdd(offsets[trackIndex], frame.height),
                    metrics.itemSpacing
                )

            case .horizontal:
                let y = MasonryValidation.finiteMultiply(CGFloat(trackIndex), trackStride)
                let frame = CGRect(
                    x: offsets[trackIndex],
                    y: y,
                    width: MasonryValidation.normalizedLayoutLength(itemSize.width),
                    height: metrics.trackSize
                )
                frames.append(frame)
                offsets[trackIndex] = MasonryValidation.finiteAdd(
                    MasonryValidation.finiteAdd(offsets[trackIndex], frame.width),
                    metrics.itemSpacing
                )
            }

            if placement == .shortestFirst {
                shortestTrackHeap.insert(
                    index: trackIndex,
                    offset: offsets[trackIndex]
                )
            }
        }

        let maxOffset = offsets.max() ?? 0
        let contentMainAxisLength = itemSizes.isEmpty
            ? 0
            : MasonryValidation.finiteSubtract(maxOffset, metrics.itemSpacing)

        switch metrics.axis {
        case .vertical:
            return MasonryLayoutResult(
                frames: frames,
                contentSize: CGSize(
                    width: contentCrossAxisLength,
                    height: contentMainAxisLength
                )
            )

        case .horizontal:
            return MasonryLayoutResult(
                frames: frames,
                contentSize: CGSize(
                    width: contentMainAxisLength,
                    height: contentCrossAxisLength
                )
            )
        }
    }

    private struct TrackNode {
        let index: Int
        let offset: CGFloat
    }

    private struct TrackHeap {
        private var storage: [TrackNode] = []

        init(offsets: [CGFloat]) {
            storage = offsets.enumerated().map { TrackNode(index: $0.offset, offset: $0.element) }
            for index in stride(from: storage.count / 2 - 1, through: 0, by: -1) {
                siftDown(from: index)
            }
        }

        mutating func removeMin() -> Int {
            guard !storage.isEmpty else { return 0 }
            if storage.count == 1 {
                return storage.removeLast().index
            }

            let result = storage[0].index
            storage[0] = storage.removeLast()
            siftDown(from: 0)
            return result
        }

        mutating func insert(index: Int, offset: CGFloat) {
            storage.append(TrackNode(index: index, offset: offset))
            siftUp(from: storage.count - 1)
        }

        private mutating func siftUp(from index: Int) {
            var child = index
            while child > 0 {
                let parent = (child - 1) / 2
                guard isOrderedBefore(storage[child], storage[parent]) else { break }
                storage.swapAt(child, parent)
                child = parent
            }
        }

        private mutating func siftDown(from index: Int) {
            var parent = index
            while true {
                let left = parent * 2 + 1
                let right = left + 1
                var candidate = parent

                if left < storage.count, isOrderedBefore(storage[left], storage[candidate]) {
                    candidate = left
                }
                if right < storage.count, isOrderedBefore(storage[right], storage[candidate]) {
                    candidate = right
                }
                guard candidate != parent else { break }
                storage.swapAt(parent, candidate)
                parent = candidate
            }
        }

        private func isOrderedBefore(_ lhs: TrackNode, _ rhs: TrackNode) -> Bool {
            if lhs.offset == rhs.offset {
                return lhs.index < rhs.index
            }
            return lhs.offset < rhs.offset
        }
    }
}
