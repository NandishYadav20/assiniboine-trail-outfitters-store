class CheckoutController < ApplicationController
  def new
    return redirect_to(cart_path, alert: "Your cart is empty.") if cart_lines.empty?

    @customer = Customer.new(customer_defaults)
  end

  # Feature 3.1.3 and 3.3.1: save the order, then send the customer to Stripe Checkout.
  def create
    @lines = cart_lines
    return redirect_to(cart_path, alert: "Your cart is empty.") if @lines.empty?

    @customer = Customer.new(customer_params)
    @customer.user = current_user if user_signed_in?
    return render(:new, status: :unprocessable_entity) unless @customer.valid?

    short = @lines.find { |l| l[:quantity] > l[:product].stock_quantity }
    return redirect_to(cart_path, alert: "Not enough stock for #{short[:product].name}.") if short

    order = nil
    Order.transaction do
      @customer.save!
      subtotal = @lines.sum { |l| l[:product].display_price * l[:quantity] }
      province = @customer.province
      breakdown = province.tax_breakdown(subtotal)
      tax_total = breakdown.values.sum

      order = Order.create!(
        customer: @customer,
        province: province,
        order_number: generate_order_number,
        status: "new",
        subtotal: subtotal,
        gst_amount: breakdown.fetch("GST", 0),
        pst_amount: breakdown.fetch("PST", 0),
        hst_amount: breakdown.fetch("HST", 0),
        total: subtotal + tax_total
      )

      @lines.each do |l|
        order.order_items.create!(product: l[:product], quantity: l[:quantity], unit_price: l[:product].display_price)
      end
    end

    stripe_session = Stripe::Checkout::Session.create(
      mode: "payment",
      customer_email: @customer.email,
      line_items: stripe_line_items(order),
      success_url: checkout_success_url + "?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: checkout_cancel_url,
      metadata: { order_number: order.order_number }
    )
    redirect_to stripe_session.url, allow_other_host: true, status: :see_other
  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe error: #{e.message}")
    redirect_to cart_path, alert: "Payment could not start. Check the Stripe keys and try again."
  end

  # Customer returns from Stripe. The webhook marks the order paid.
  def success
    stripe_session = Stripe::Checkout::Session.retrieve(params[:session_id])
    order = Order.find_by!(order_number: stripe_session.metadata["order_number"])
    session[:cart] = {}
    redirect_to order_confirmation_path(order.order_number),
                notice: "Thank you! Your payment is being confirmed. The status updates shortly."
  rescue Stripe::StripeError, ActiveRecord::RecordNotFound
    redirect_to cart_path, alert: "We could not confirm the payment."
  end

  def cancel
    redirect_to cart_path, alert: "Payment was cancelled. Your cart is still saved."
  end

  def confirmation
    @order = Order.includes(order_items: :product).find_by!(order_number: params[:order_number])
  end

  private

  def stripe_line_items(order)
    items = order.order_items.includes(:product).map do |item|
      {
        quantity: item.quantity,
        price_data: {
          currency: "cad",
          unit_amount: (item.unit_price * 100).round,
          product_data: { name: item.product.name }
        }
      }
    end
    { "GST" => order.gst_amount, "PST" => order.pst_amount, "HST" => order.hst_amount }.each do |name, amount|
      next unless amount.to_f.positive?

      items << {
        quantity: 1,
        price_data: { currency: "cad", unit_amount: (amount * 100).round, product_data: { name: name } }
      }
    end
    items
  end

  def customer_defaults
    return {} unless user_signed_in?

    {
      first_name: current_user.first_name,
      last_name: current_user.last_name,
      email: current_user.email,
      phone: current_user.phone,
      address_line: current_user.address_line,
      city: current_user.city,
      postal_code: current_user.postal_code,
      province_id: current_user.province_id
    }
  end

  def customer_params
    params.require(:customer).permit(:first_name, :last_name, :email, :phone, :address_line,
                                     :city, :province_id, :postal_code)
  end

  def generate_order_number
    "ATO-#{Time.current.strftime('%Y%m%d')}-#{SecureRandom.hex(3).upcase}"
  end
end
