import SwiftUI

struct ScreenshotRouteView: View {
    private var route: String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-example"),
              arguments.indices.contains(arguments.index(after: index)) else {
            return nil
        }
        return arguments[arguments.index(after: index)]
    }

    var body: some View {
        switch route {
        case "basic", "vertical":
            BasicMasonryExampleView()
        case "horizontal":
            HorizontalRowsExampleView()
        case "placement":
            PlacementComparisonExampleView()
        case "edge-cases":
            EdgeCasesExampleView()
        case "adaptive":
            AdaptiveColumnsExampleView()
        default:
            ExamplesHomeView()
        }
    }
}
