class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0 }

  after_save :touch_cart_last_interaction
  after_destroy :touch_cart_last_interaction

  def total_price
    quantity * product.price
  end

  private

  def touch_cart_last_interaction
    cart.touch_last_interaction
  end
end
