import SwiftUI

@main
struct SwiftUIMasonryLayoutsExamplesApp: App {
    var body: some Scene {
        WindowGroup {
#if DEBUG
            ScreenshotRouteView()
#else
            ExamplesHomeView()
#endif
        }
    }
}
