class Cart < ApplicationRecord
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  validates_numericality_of :total_price, greater_than_or_equal_to: 0

  before_save :update_total_price
  before_create :set_last_interaction_at

  def calculate_total_price
    cart_items.includes(:product).sum { |item| item.total_price }
  end

  def mark_as_abandoned
    update(abandoned_at: Time.current) if abandoned_at.nil?
  end

  def abandoned?
    abandoned_at.present?
  end

  def remove_if_abandoned
    destroy if abandoned?
  end

  def inactive_for_three_hours?
    last_interaction_at.present? && last_interaction_at < 3.hours.ago
  end

  def abandoned_for_seven_days?
    abandoned? && abandoned_at < 7.days.ago
  end

  def touch_last_interaction
    update_column(:last_interaction_at, Time.current)
  end

  private

  def update_total_price
    self.total_price = calculate_total_price
  end

  def set_last_interaction_at
    self.last_interaction_at ||= Time.current
  end
end
