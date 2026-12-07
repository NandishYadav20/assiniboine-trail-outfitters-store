class CartController < ApplicationController
  def show
    @lines = cart_lines
    @subtotal = @lines.sum { |l| l[:product].display_price * l[:quantity] }
  end

  def add
    product = Product.available.find(params[:product_id])
    return redirect_to(product_path(product), alert: "Sorry, #{product.name} is out of stock.") if product.stock_quantity < 1

    qty = params[:quantity].to_i.clamp(1, product.stock_quantity)
    key = product.id.to_s
    session[:cart] = cart.merge(key => [ cart[key].to_i + qty, product.stock_quantity ].min)
    # Custom flash hash, rendered by shared/_flash
    flash[:cart_added] = { "name" => product.name, "quantity" => qty }
    redirect_to cart_path
  end

  def update_item
    product = Product.available.find(params[:product_id])
    qty = params[:quantity].to_i
    key = product.id.to_s

    if qty < 1
      session[:cart] = cart.except(key)
      redirect_to cart_path, notice: "#{product.name} removed from your cart."
    else
      session[:cart] = cart.merge(key => [ qty, product.stock_quantity ].min)
      redirect_to cart_path, notice: "Cart updated."
    end
  end

  def remove_item
    session[:cart] = cart.except(params[:product_id].to_s)
    redirect_to cart_path, notice: "Item removed from your cart."
  end
end
