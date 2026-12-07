class OrdersController < ApplicationController
  before_action :authenticate_user!

  def index
    @orders = Order.for_user(current_user).includes(:province, order_items: :product).order(created_at: :desc)
  end
end
