import CoreGraphics
import SwiftUI

@available(iOS 26.0, *)
internal enum MasonryValidation {
    /// Prevents malformed or adversarial input from turning into an unbounded
    /// allocation in the layout engine.
    static let maximumTrackCount = 256
    /// Prevents malformed geometry from propagating unreasonably large values
    /// into SwiftUI frames and content sizes.
    static let maximumLayoutLength: CGFloat = 1_000_000

    static func normalizedSpacing(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 0 }
        return min(max(0, value), maximumLayoutLength)
    }

    static func normalizedFixedTrackCount(_ value: Int) -> Int {
        normalizedTrackCount(value)
    }

    static func normalizedTrackCount(_ value: Int) -> Int {
        min(max(1, value), maximumTrackCount)
    }

    static func normalizedAdaptiveMinimum(_ value: CGFloat) -> CGFloat {
        guard value.isFinite, value > 0 else { return 1 }
        return value
    }

    static func normalizedLength(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 0 }
        return max(0, value)
    }

    static func normalizedLayoutLength(_ value: CGFloat) -> CGFloat {
        min(normalizedLength(value), maximumLayoutLength)
    }

    static func normalizedMeasuredSize(_ size: CGSize, axis: Axis, trackSize: CGFloat) -> CGSize {
        switch axis {
        case .vertical:
            return CGSize(width: normalizedLayoutLength(trackSize), height: normalizedLayoutLength(size.height))
        case .horizontal:
            return CGSize(width: normalizedLayoutLength(size.width), height: normalizedLayoutLength(trackSize))
        }
    }

    static func finiteAdd(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat {
        let result = lhs + rhs
        guard result.isFinite else { return maximumLayoutLength }
        return normalizedLayoutLength(result)
    }

    static func finiteMultiply(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat {
        if lhs == 0 || rhs == 0 {
            return 0
        }

        let result = lhs * rhs
        guard result.isFinite else { return maximumLayoutLength }
        return normalizedLayoutLength(result)
    }

    static func finiteSubtract(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat {
        if lhs >= maximumLayoutLength {
            return maximumLayoutLength
        }

        let result = lhs - rhs
        guard result.isFinite else { return 0 }
        return normalizedLayoutLength(result)
    }
}
