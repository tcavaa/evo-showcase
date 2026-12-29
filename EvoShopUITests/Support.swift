import XCTest

class EvoTestCase: XCTestCase {
    var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-sessionEmail", ""] // start signed out, whatever an earlier test saved
        app.launch()
        XCTAssertTrue(app.buttons["Menu"].waitForExistence(timeout: 15))
    }

    func button(_ id: String) -> XCUIElement { app.buttons[id].firstMatch }
    func text(_ value: String) -> XCUIElement { app.staticTexts[value].firstMatch }

    func see(_ element: XCUIElement, _ timeout: TimeInterval = 8, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "Missing \(element)", file: file, line: line)
    }

    /// Brings the element between the site header and whatever covers the bottom (keyboard or chat button), then taps it.
    func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        see(element, file: file, line: line)
        clear(element)
        element.tap()
    }

    private func clear(_ element: XCUIElement) {
        for _ in 0..<25 {
            let screen = app.frame, keyboard = app.keyboards.firstMatch
            let bottom = keyboard.exists && keyboard.frame.minY > 300 ? keyboard.frame.minY - 10 : screen.maxY - 90
            let y = element.frame.midY
            // While typing, the target is always page content, so it must also sit below the site header.
            let top: CGFloat = keyboard.exists ? 245 : 0
            if element.isHittable, y > top, y < bottom { return }
            let up = y > 300
            let middle = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 8, dy: up ? 380 : 260))
            let distance = up ? -min(140, max(40, y - bottom + 60)) : 120
            middle.press(forDuration: 0.05, thenDragTo: middle.withOffset(CGVector(dx: 0, dy: distance)), withVelocity: .default, thenHoldForDuration: 0.1)
        }
    }

    func scroll(to element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<14 where !(element.exists && element.isHittable) { app.swipeUp(velocity: 1200) }
        XCTAssertTrue(element.exists, "Couldn't scroll to \(element)", file: file, line: line)
    }

    func toTop() { for _ in 0..<2 { app.swipeDown(velocity: 700) }; see(button("Menu")) }

    func menu(_ items: String...) {
        tap(button("Menu"))
        for item in items { tap(button(item)) }
    }

    func signIn() {
        tap(button("Account"))
        fillLogin()
        see(text("Hi, Nora"))
    }

    func fillLogin(email: String = "visitor@example.com", password: String = "12345678") {
        type(email, in: "Email")
        type(password, in: "Password", secure: true)
        tap(button("sign-in"))
    }

    func type(_ value: String, in label: String, secure: Bool = false) {
        let field = secure ? app.secureTextFields[label].firstMatch : app.textFields[label].firstMatch
        tap(field)
        field.typeText(value)
    }

    func shot(_ name: String, settle: TimeInterval = 2.5) {
        Thread.sleep(forTimeInterval: settle)
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
