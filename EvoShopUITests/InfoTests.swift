import XCTest

final class InfoTests: EvoTestCase {
    func testTrips() {
        menu("Book a Trip"); see(button("trip")); shot("trips")
        tap(button("trip")); see(text("What's included")); shot("trip")
    }

    func testStoresRentalsServices() {
        menu("Find a Store"); see(button("location")); shot("stores")
        tap(button("location")); see(text("Store Hours")); shot("store"); app.swipeUp(); shot("store-map")
        toTop(); menu("Reserve a Rental"); see(text("Reserve a Rental")); shot("rentals")
        tap(button("book-rental")); toTop()
        menu("Service Your Gear"); see(text("Tune Up, Roll Out")); shot("services")
    }

    func testMembershipAboutBrands() {
        menu("Join Membership"); see(text("How it Works")); shot("membership")
        toTop(); menu("Explore evo"); see(text("From a garage to a global crew")); shot("about")
        toTop(); menu("Brands"); see(text("Brands")); shot("brands")
    }

    func testContactForm() {
        menu("Ask an Expert"); see(text("Contact Us")); shot("contact")
        type("Sam", in: "Name"); type("sam@example.com", in: "Email")
        let message = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Message' AND (elementType == 49 OR elementType == 52)")).firstMatch
        tap(message); message.typeText("Hello from the test")
        app.swipeUp()
        tap(button("send-message")); see(text("Message received"))
    }

    func testChat() {
        tap(button("Chat with us")); see(text("Chat with evo"))
        tap(button("Where's my order?"))
        see(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Sign in and open Orders'")).firstMatch); shot("chat")
        tap(button("Close chat")); see(button("Menu"))
    }

    func testHelpAndGuide() {
        scroll(to: button("Help")); tap(button("Help")); tap(button("Returns"))
        see(text("How do I start a return?")); shot("help")
        scroll(to: button("Help")); tap(button("Help")); tap(button("Guides & Reviews"))
        see(text("Guides & Reviews")); shot("guides")
        tap(app.buttons.matching(NSPredicate(format: "label CONTAINS 'How to Choose Skis'")).firstMatch)
        see(text("Waist width")); shot("guide")
    }
}
