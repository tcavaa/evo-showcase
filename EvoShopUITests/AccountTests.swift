import XCTest

final class AccountTests: EvoTestCase {
    func testLoginErrorsThenAnyEmailIsRemembered() {
        tap(button("Account")); shot("login")
        fillLogin(email: "not-an-email", password: "wrong")
        see(text("Please enter a valid email address."))
        let email = app.textFields["Email"], password = app.secureTextFields["Password"]
        tap(email); email.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 14) + "sky.walker@example.org")
        tap(button("sign-in")); see(text("Incorrect password. Please try again.")); shot("login-error")
        tap(password); password.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 8) + "12345678")
        tap(button("sign-in"))
        see(text("Hi, Nora")); see(text("sky.walker@example.org")); shot("account")

        app.launchArguments = []
        app.launch()
        tap(button("Account")); see(text("sky.walker@example.org"))
        tap(button("All orders")); tap(button("order-card")); see(text("sky.walker@example.org")); shot("order-email")
        toTop(); toTop(); menu("Ask an Expert"); see(app.textFields["Email"])
        XCTAssertEqual(app.textFields["Email"].value as? String, "sky.walker@example.org")
        toTop(); tap(button("Account"))
        scroll(to: button("sign-out")); tap(button("sign-out")); see(button("Menu"))
        app.launch()
        tap(button("Account")); see(button("sign-in"))
    }

    func testOrdersAndInvoice() {
        signIn()
        tap(button("All orders"))
        see(button("order-card")); shot("orders")
        show("Delivered"); XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 3)
        show("Open"); XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 2)
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 1))
        see(text("Order 7281907S")); shot("order")
        tap(button("order-progress")); see(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Order placed'")).firstMatch)
        scroll(to: button("view-invoice")); shot("order-bottom"); button("view-invoice").tap()
        see(text("INV-7281907S")); shot("invoice")
        tap(button("share-pdf")); shot("share-pdf")
    }

    private func show(_ filter: String) { tap(button("filter-orders")); tap(button(filter)) }

    func testDiscountedOrder() {
        signIn(); tap(button("All orders")); see(text("Welcome, Nora! You have 1,840 points"))
        XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 6)
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 0))
        see(text("Order 7284193S")); shot("discount-order")
        see(text("Winter Sale (25% off)")); see(text("-$75.24")); see(text("$248.85"))
        tap(button("view-invoice")); see(text("SAMPLE INVOICE")); see(text("INV-7284193S")); shot("discount-invoice")
    }

    func testReturnAndCancel() {
        signIn(); tap(button("All orders"))
        tap(button("order-card")); see(text("Order 7284193S"))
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
