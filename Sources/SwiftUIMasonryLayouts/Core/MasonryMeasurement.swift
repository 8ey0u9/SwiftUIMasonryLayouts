import CoreGraphics
import SwiftUI

@available(iOS 26.0, *)
internal struct MasonryMeasurement: Equatable {
    let axis: Axis
    let trackSize: CGFloat
    let measuredSize: CGSize

    var normalizedSize: CGSize {
        MasonryValidation.normalizedMeasuredSize(
            measuredSize,
            axis: axis,
            trackSize: trackSize
        )
    }

    static func == (lhs: MasonryMeasurement, rhs: MasonryMeasurement) -> Bool {
        lhs.normalizedSize == rhs.normalizedSize
    }
}
