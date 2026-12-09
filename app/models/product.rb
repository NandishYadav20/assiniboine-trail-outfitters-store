class Product < ApplicationRecord
  belongs_to :category
  has_many :order_items, dependent: :restrict_with_error
  has_many :product_tags, dependent: :destroy
  has_many :tags, through: :product_tags
  has_one_attached :image

  attribute :active, :boolean, default: true
  validates :active, inclusion: { in: [ true, false ] }

  validates :name, :description, presence: true
  validates :sku, presence: true, uniqueness: true
  validates :price, numericality: { greater_than: 0 }
  validates :sale_price, numericality: { greater_than: 0 }, allow_nil: true
  validate :sale_price_below_price
  validates :stock_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :available, -> { where(active: true) }
  scope :in_category, ->(id) { where(category_id: id) if id.present? }
  scope :keyword, lambda { |q|
    if q.present?
      where("LOWER(products.name) LIKE :q OR LOWER(products.description) LIKE :q", q: "%#{q.to_s.downcase}%")
    end
  }
  scope :on_sale, -> { where.not(sale_price: nil) }
  scope :new_arrivals, -> { where("products.created_at >= ?", 3.days.ago) }
  scope :recently_updated, -> { where("products.updated_at >= ?", 3.days.ago).where("products.created_at < ?", 3.days.ago) }

  # Admin types tags as "boots, winter, sale" in one text box
  def tag_list
    tags.map(&:name).sort.join(", ")
  end

  def tag_list=(value)
    names = value.to_s.split(",").map { |n| n.strip.downcase }.reject(&:blank?).uniq
    self.tags = names.map { |name| Tag.find_or_create_by!(name: name) }
  end

  def on_sale?
    sale_price.present?
  end

  def display_price
    on_sale? ? sale_price : price
  end

  private

  def sale_price_below_price
    return if sale_price.blank? || price.blank?

    errors.add(:sale_price, "must be less than the regular price") if sale_price >= price
  end
end
