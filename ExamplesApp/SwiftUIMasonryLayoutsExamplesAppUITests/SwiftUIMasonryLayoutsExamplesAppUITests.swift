import XCTest

final class SwiftUIMasonryLayoutsExamplesAppUITests: XCTestCase {
    func test_examplesHomeShowsAllExamples() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Examples"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Basic Masonry"].exists)
        XCTAssertTrue(app.staticTexts["Horizontal Rows"].exists)
        XCTAssertTrue(app.staticTexts["Adaptive Columns"].exists)
        XCTAssertTrue(app.staticTexts["Adaptive Rows"].exists)
        XCTAssertTrue(app.staticTexts["Placement Comparison"].exists)
        XCTAssertTrue(app.staticTexts["Direct Layout"].exists)
        XCTAssertTrue(app.staticTexts["Edge Cases"].exists)
    }

    func testBasicMasonryExampleOpens() {
        let app = XCUIApplication()
        app.launch()

        app.staticTexts["Basic Masonry"].tap()

        XCTAssertTrue(app.navigationBars["Basic Masonry"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["One"].exists)
    }

    func testHorizontalRowsExampleOpens() {
        let app = XCUIApplication()
        app.launch()

        app.staticTexts["Horizontal Rows"].tap()

        XCTAssertTrue(app.navigationBars["Horizontal Rows"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["One"].exists)
    }

    func testAdaptiveColumnsExampleOpens() {
        let app = XCUIApplication()
        app.launch()

        app.staticTexts["Adaptive Columns"].tap()

        XCTAssertTrue(app.navigationBars["Adaptive Columns"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["One"].exists)
    }
}
