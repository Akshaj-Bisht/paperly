import XCTest

final class LibraryTests: XCTestCase {
    @MainActor
    func testNotebookLifecycle() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-isolatedUITest"]
        app.launch()
        func tap(_ title: String) {
            let button = app.buttons[title].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout: 8), title)
            button.tap()
        }
        XCTAssertTrue(app.staticTexts["No notebooks yet"].waitForExistence(timeout: 10))
        tap("Create notebook")
        let name = app.textFields["Notebook name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("Synthetic")
        tap("Create")
        XCTAssertTrue(app.buttons["Pen"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["Undo"].isEnabled)
        tap("Pencil")
        XCTAssertTrue(app.buttons["Pencil"].isSelected)
        tap("Library")
        tap("Options for Synthetic")
        tap("Rename")
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText(" A")
        tap("Save")
        tap("Synthetic A")
        tap("Library")
        tap("Options for Synthetic A")
        tap("Move to Trash…")
        tap("Move to Trash")
        XCTAssertTrue(app.staticTexts["No notebooks yet"].waitForExistence(timeout: 5))
        tap("Trash")
        tap("Restore Synthetic A")
    }
}
