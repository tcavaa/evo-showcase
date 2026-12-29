import XCTest

final class AccountTests: EvoTestCase {
    func testWrongPasswordThenManualSignIn() {
        tap(button("Account")); shot("login")
        type("jamie@example.com", in: "Email")
        type("wrong", in: "Password", secure: true)
        tap(button("sign-in")); see(app.descendants(matching: .any)["login-error"].firstMatch); shot("login-error")
        let field = app.secureTextFields["Password"]
        tap(field); field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 8) + "powder2027")
        tap(button("sign-in"))
        see(text("Hi, Jamie")); shot("account")
        scroll(to: button("sign-out"))
        if !button("sign-out").isHittable {
            // iOS offers to save a typed password. Its prompt belongs to another process, so press "Not Now" by position.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.317, dy: 0.627)).tap()
            Thread.sleep(forTimeInterval: 1.5)
        }
        tap(button("sign-out"))
        see(text("Sign In"))
    }

    func testOrdersAndInvoice() {
        signIn()
        tap(button("All orders"))
        see(button("order-card")); shot("orders")
        show("Delivered"); XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 3)
        show("Open"); XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 2)
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 1))
        see(text("Order EVO-20481907")); shot("order")
        tap(button("order-progress")); see(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Order placed'")).firstMatch)
        scroll(to: button("view-invoice")); shot("order-bottom"); button("view-invoice").tap()
        see(text("INV-20481907")); shot("invoice")
        tap(button("share-pdf")); shot("share-pdf")
    }

    private func show(_ filter: String) { tap(button("filter-orders")); tap(button(filter)) }

    func testCaseyDiscountedOrder() {
        tap(button("Account")); tap(button("casey-sign-in")); see(text("Hi, Casey")); shot("casey-account")
        tap(button("All orders")); see(text("Welcome, Casey! You have 965 points")); shot("casey-orders")
        XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 6)
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 1))
        see(text("Order EVO-20472816")); shot("casey-order")
        see(text("Winter Sale (25% off)")); see(text("-$75.24")); see(text("$248.85"))
        tap(button("view-invoice")); see(text("SAMPLE INVOICE")); see(text("INV-20472816")); shot("casey-invoice")
    }

    func testReturnAndCancel() {
        signIn(); tap(button("All orders"))
        tap(button("order-card")); see(text("Order EVO-20484113"))
        scroll(to: button("Cancel Order")); button("Cancel Order").tap()
        app.alerts.buttons["Cancel Order"].tap()
        XCTAssertTrue(button("Cancel Order").waitForNonExistence(timeout: 5))
        toTop(); toTop(); tap(button("back")); show("Delivered"); tap(button("order-card"))
        scroll(to: button("Start a Return")); button("Start a Return").tap()
        app.alerts.buttons["Start Return"].tap()
        XCTAssertTrue(button("Start a Return").waitForNonExistence(timeout: 5))
        toTop(); toTop(); tap(button("Buy again")); see(button("checkout"))
    }

    func testInvoicesAddressesPayment() {
        signIn()
        let rows = app.buttons
        func row(_ name: String) -> XCUIElement { rows.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch }
        tap(row("Invoices")); see(button("invoice-row")); XCTAssertEqual(rows.matching(identifier: "invoice-row").count, 6); shot("invoices")
        toTop(); tap(button("back"))
        tap(row("Addresses")); see(text("Cabin")); tap(button("back"))
        tap(row("Payment")); see(text("Visa ending in 4242"))
    }

    func testCreateAccount() {
        tap(button("Account"))
        tap(button("Create Account"))
        type("Sam", in: "First name"); type("Field", in: "Last name"); type("sam@example.com", in: "Email")
        type("secret1", in: "Password (6 or more characters)", secure: true)
        tap(button("Join Free")); see(text("Hi, Sam"))
    }

    func testTrackOrder() {
        menu("Track Order")
        tap(button("sample-order")); tap(button("track"))
        see(text("track-result")); shot("track")
    }
}
