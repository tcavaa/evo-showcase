import XCTest

final class ShopTests: EvoTestCase {
    func testHomeScrollsToFooter() {
        shot("home-1", settle: 6)
        for index in 2...9 { app.swipeUp(velocity: 900); shot("home-\(index)") }
        scroll(to: button("evo Family"))
        tap(button("Help")); see(button("Returns"))
        shot("footer")
    }

    func testMenuListingFilterAndBack() {
        tap(button("Menu")); shot("menu")
        tap(button("Ski")); shot("submenu")
        tap(button("Skis"))
        see(text("5 Items")); shot("listing")
        tap(button("filter")); shot("filter")
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Salomon'")).firstMatch)
        tap(button("apply-filter"))
        see(text("2 Items"))
        toTop(); tap(button("back"))
        see(text("Gear Up for the Season"))
    }

    func testProductToOrder() {
        menu("Snowboard", "Snowboards")
        tap(button("product-card"))
        see(text("product-title")); shot("product", settle: 4)
        scroll(to: button("add-to-cart"))
        button("add-to-cart").tap()
        see(text("size-error")); shot("size-error")
        tap(button("size"))
        tap(button("add-to-cart"))
        see(button("checkout")); shot("cart")
        tap(button("Increase quantity"))
        XCTAssertEqual(app.staticTexts["quantity"].firstMatch.label, "2")
        let promo = app.textFields["Promo code"]
        tap(promo); promo.typeText("NOPE"); tap(button("Apply")); see(text("That code isn't valid"))
        tap(promo); promo.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 6) + "POWDER10\n"); see(text("Discount"), 5)
        tap(button("checkout"))
        see(text("Sign in to check out")); shot("checkout-login")
        tap(button("demo-sign-in"))
        see(text("Ship to")); shot("checkout")
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Express'")).firstMatch)
        button("place-order").tap()
        see(text("You're all set")); shot("confirmation")
        tap(button("view-order"))
        see(text("Order EVO-20491006")); shot("new-order")
        XCTAssertTrue(button("Cart, 0 items").exists)
    }

    func testCartRemoveAndEmpty() {
        tap(button("Cart, 0 items")); see(text("Your cart is empty.")); shot("cart-empty")
        tap(button("Continue Shopping"))
        menu("Skate", "Skateboards")
        tap(button("product-card")); see(text("product-title"))
        scroll(to: button("add-to-cart")); button("add-to-cart").tap()
        tap(button("Decrease quantity"))
        see(text("Your cart is empty."))
    }

    func testSearch() {
        let field = app.textFields["search"]
        tap(field); see(text("Popular searches")); shot("search-empty")
        field.typeText("smith")
        see(button("suggestion")); shot("search")
        field.typeText("\n")
        see(text("Results for “smith”"))
        toTop(); tap(field); field.typeText("zzzz\n")
        see(text("No results for “zzzz”"))
    }

    func testWishlist() {
        menu("Sale"); see(button("product-card")); shot("sale")
        tap(button("Save to wishlist"))
        toTop(); menu("Wishlist")
        see(button("product-card")); shot("wishlist")
        tap(button("Remove from wishlist"))
        see(text("Nothing saved yet"))
    }
}
