# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Running the tests

Run the Rails tests with `rails test`. Run the end-to-end test with `npm install`, then `npm run cy:run` while `rails server` is running.

## Features

- Product catalogue with categories, search, sale prices and tags.
- Session cart and checkout with GST, PST and HST by province.
- Stripe Checkout with a webhook that marks orders as paid.
- Admin area for products, categories, orders, provinces and pages.
