class Order < ApplicationRecord
  belongs_to :user
  belongs_to :product
  validates :quantity, numericality: { greater_than: 0 }, presence: true
  validates :status, inclusion: { in: [ "pending", "shipped", "delivered" ] }
end
