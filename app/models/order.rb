class Order < ApplicationRecord
  STATUSES = %w[new paid shipped].freeze

  belongs_to :customer
  belongs_to :province
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  attribute :status, :string, default: "new"

  validates :order_number, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }
  validates :payment_id, uniqueness: true, allow_nil: true
  validates :paid_at, presence: true, if: -> { status == "paid" }
  validates :subtotal, :total, :gst_amount, :pst_amount, :hst_amount,
            numericality: { greater_than_or_equal_to: 0 }

  scope :for_user, ->(user) { joins(:customer).where(customers: { user_id: user.id }) }

  def tax_total
    gst_amount + pst_amount + hst_amount
  end
end
