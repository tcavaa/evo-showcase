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

    /// Every sign-in shows exactly the orders in the design.
    func testOrdersMatchDesign() {
        signIn(); tap(button("All orders")); see(button("order-card")); shot("orders")
        let expected = [("Delivered Dec 16", "6134380S · $311.24 USD"), ("Delivered Dec 7", "6064260S · $97.88 USD"),
                        ("Delivered Sep 17", "5836316S · $309.99 USD"), ("Delivered Sep 15", "5831232S · $61.24 USD"),
                        ("Delivered Mar 19", "25338381W · $139.99 USD"), ("Confirmed", "23145964W · $173.97 USD")]
        let cards = app.buttons.matching(identifier: "order-card")
        XCTAssertEqual(cards.count, expected.count)
        for (index, order) in expected.enumerated() {
            XCTAssertEqual(cards.element(boundBy: index).label, "\(order.0), \(order.1)")
        }
        app.swipeUp(); shot("orders-2"); app.swipeUp(); shot("orders-3")
    }

    func testLastOrder() {
        signIn(); tap(button("All orders"))
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 5))
        see(text("Order 23145964W")); see(text("We've got your order")); see(text("Ride Jackson Snowboard Boots 2025")); shot("last-order")
        tap(button("Buy again")); see(button("checkout"))
    }

    func testOrdersAndInvoice() {
        signIn()
        tap(button("All orders"))
        see(button("order-card"))
        show("Delivered"); XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 5)
        show("Open"); XCTAssertEqual(app.buttons.matching(identifier: "order-card").count, 1)
        show("All")
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 3))
        see(text("Order 5831232S")); see(text("Arc'teryx Mallow Toque")); see(text("Armada Murph Windbreaker - Unisex")); shot("order")
        tap(button("order-progress")); see(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Order placed'")).firstMatch)
        scroll(to: button("view-invoice")); shot("order-bottom"); button("view-invoice").tap()
        see(text("INV-5831232S")); shot("invoice")
        tap(button("share-pdf")); shot("share-pdf")
    }

    func testOrderedProductOpens() {
        signIn(); tap(button("All orders"))
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 3))
        tap(text("Arc'teryx Mallow Toque")); see(text("product-title")); shot("past-product")
    }

    /// A product opened from an order shows the price and size that were bought.
    func testOrderedProductMatchesOrder() {
        signIn(); tap(button("All orders"))
        tap(app.buttons.matching(identifier: "order-card").element(boundBy: 1))
        tap(text("Salomon S/Pro Supra BOA 100 Ski Boots 2026 - Used")); see(text("product-title"))
        see(app.staticTexts.matching(NSPredicate(format: "label CONTAINS '$163.13'")).firstMatch); shot("ordered-product")
        scroll(to: text("Size: 26.5 - Damaged Packaging")); shot("ordered-size")
        let sizes = app.buttons.matching(identifier: "size")
        XCTAssertEqual(sizes.matching(NSPredicate(format: "selected == true")).firstMatch.label, "26.5 - Damaged Packaging")
    }

    private func show(_ filter: String) { tap(button("filter-orders")); tap(button(filter)) }

    func testReturnAndCancel() {
        signIn(); tap(button("All orders")); show("Open")
        tap(button("order-card")); see(text("Order 23145964W"))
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
