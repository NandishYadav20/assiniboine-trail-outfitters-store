class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :rememberable, :validatable

  belongs_to :province, optional: true
  has_many :customers, dependent: :nullify

  # Address is required once the customer saves their account details (feature 3.1.5).
  validates :first_name, :last_name, :address_line, :city, presence: true, on: :update
  validates :postal_code,
            presence: true,
            format: { with: /\A[A-Za-z]\d[A-Za-z][ -]?\d[A-Za-z]\d\z/, message: "must be a valid Canadian postal code" },
            on: :update
end
