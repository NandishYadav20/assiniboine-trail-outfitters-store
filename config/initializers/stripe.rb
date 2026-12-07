# Keys come from environment variables so they are never saved in the project.
# Set STRIPE_SECRET_KEY before starting the server (use the test key, sk_test_...).
Stripe.api_key = ENV["STRIPE_SECRET_KEY"]
