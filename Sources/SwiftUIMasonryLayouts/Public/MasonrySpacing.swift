import CoreGraphics

@available(iOS 26.0, *)
public struct MasonrySpacing: Hashable, Sendable {
    public var crossAxis: CGFloat
    public var mainAxis: CGFloat

    public init(crossAxis: CGFloat = 8, mainAxis: CGFloat = 8) {
        self.crossAxis = crossAxis
        self.mainAxis = mainAxis
    }

    public static let zero = MasonrySpacing(crossAxis: 0, mainAxis: 0)
}
