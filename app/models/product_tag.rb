# Join model: connects products and tags (many-to-many, feature 4.2.2 and 4.2.5)
class ProductTag < ApplicationRecord
  belongs_to :product
  belongs_to :tag

  validates :tag_id, uniqueness: { scope: :product_id }
end
