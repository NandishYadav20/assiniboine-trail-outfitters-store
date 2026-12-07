class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: %i[show update]

  def index
    @orders = Order.includes(:customer, :province, order_items: :product).order(created_at: :desc)
  end

  def show; end

  def update
    if @order.update(status: params.require(:order).require(:status))
      redirect_to admin_order_path(@order), notice: "Order status updated."
    else
      redirect_to admin_order_path(@order), alert: "Could not update the status."
    end
  end

  private

  def set_order
    @order = Order.includes(:customer, :province, order_items: :product).find(params[:id])
  end
end
