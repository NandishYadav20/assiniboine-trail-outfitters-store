class PagesController < ApplicationController
  def home
    @categories = Category.order(:name)
    @new_products = Product.available.includes(:category).order(created_at: :desc).limit(8)
  end

  # Feature 1.4: content comes from the editable Page records
  def about
    @page = Page.find_by!(slug: "about")
  end

  def contact
    @page = Page.find_by!(slug: "contact")
  end
end
