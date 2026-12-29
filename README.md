# evo app showcase

A native iPhone app (SwiftUI, iOS 18 or later) that follows evo.com's phone website. It is a front-end demo: no server, no database, no real payments.

## Run it

Open `EvoShop.xcodeproj` in Xcode, choose an iPhone simulator and press Run. The first launch needs internet because photos load from evo's website.

## Sign in

Tap the person icon and enter any email with the password `12345678`. Any other password shows the error message. The app shows the email you used and stays signed in until you sign out. Everyone who signs in sees the same six orders, taken from the design.

## What is real and what is sample data

- Product names, prices and photos come from evo.com and may be out of date.
- Order numbers, dates, totals and products match the design. The sizes, price split and other order details are samples.
- People, tracking numbers, ratings, reviews, trip details and rental rates are invented. Invoices are marked as samples.
- Only the sign-in is saved, on the phone itself. The cart, new orders and wishlist changes reset when the app closes.
- The fonts are the closest ones built into iOS, not evo's own.

This project isn't affiliated with evo. Get their permission before publishing it with their name, logo or photos.

## Tests

Press Command-U in Xcode to run the UI tests in `EvoShopUITests`.
