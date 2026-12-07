# Stripe calls this URL when a payment finishes. It is not a page for customers.
class WebhooksController < ApplicationController
  skip_forgery_protection

  def stripe
    payload = request.body.read
    signature = request.env["HTTP_STRIPE_SIGNATURE"]
    event = Stripe::Webhook.construct_event(payload, signature, ENV["STRIPE_WEBHOOK_SECRET"])

    mark_paid(event.data.object) if event.type == "checkout.session.completed"
    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError
    head :bad_request
  end

  private

  # Feature 3.2.2: status moves from new to paid when the processor confirms payment.
  # Stock is reduced only after payment, so cancelled checkouts don't use up stock.
  def mark_paid(stripe_session)
    order = Order.find_by(order_number: stripe_session.metadata["order_number"])
    return if order.nil? || order.status == "paid"

    Order.transaction do
      order.update!(status: "paid", payment_id: stripe_session.id, paid_at: Time.current)
      order.order_items.includes(:product).each do |item|
        item.product.decrement!(:stock_quantity, item.quantity)
      end
    end
  end
end
