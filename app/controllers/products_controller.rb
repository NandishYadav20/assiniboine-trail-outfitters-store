class ProductsController < ApplicationController
  FILTERS = %w[on_sale new_arrivals recently_updated].freeze

  def index
    @filters = Array(params[:filters]) & FILTERS
    products = Product.available.includes(:category).order(:name)
    @filters.each { |filter| products = products.public_send(filter) }
    @products = products.page(params[:page]).per(12)
  end

  # Session use (4.2.3): remember the last five products viewed
  def show
    @product = Product.available.includes(:category, :tags).find(params[:id])
    recent_ids = Array(session[:recently_viewed]).map(&:to_i)
    @recently_viewed = Product.available.where(id: recent_ids - [ @product.id ]).includes(:category)
    session[:recently_viewed] = ([ @product.id ] + recent_ids).uniq.first(5)
  end

  def search
    @categories = Category.order(:name)
    @q = params[:q].to_s.strip
    @category_id = params[:category_id].presence
    products = Product.available.in_category(@category_id).keyword(@q).includes(:category).order(:name)
    @products = products.page(params[:page]).per(12)
  end
end
