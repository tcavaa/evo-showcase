# evo app showcase

A native iPhone app (SwiftUI, iOS 18 or later) that follows evo.com's phone website. It is a front-end demo: no server, no database, no real payments.

## Run it

Open `EvoShop.xcodeproj` in Xcode, choose an iPhone simulator and press Run. The first launch needs internet because photos load from evo's website.

## Sign in

Tap the person icon, then **Use Demo Account** (Jamie) or **Use Casey's Demo Account**. The logins are in `EvoShop/Models/DemoData.swift`.

## What is real and what is sample data

- Product names, prices and photos come from evo.com and may be out of date.
- People, orders, tracking numbers, ratings, reviews, trip details and rental rates are invented. Invoices are marked as samples.
- The app forgets everything when it closes, so each launch starts fresh.
- The fonts are the closest ones built into iOS, not evo's own.

This project isn't affiliated with evo. Get their permission before publishing it with their name, logo or photos.

## Tests

Press Command-U in Xcode to run the UI tests in `EvoShopUITests`.
