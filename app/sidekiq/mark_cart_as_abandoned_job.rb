class MarkCartAsAbandonedJob
  include Sidekiq::Job

  def perform(*args)
    mark_inactive_carts_as_abandoned
    remove_old_abandoned_carts
  end

  private

  def mark_inactive_carts_as_abandoned
    Cart.where('last_interaction_at < ? AND abandoned_at IS NULL', 3.hours.ago)
        .find_each do |cart|
      cart.mark_as_abandoned
      Rails.logger.info "Cart #{cart.id} marked as abandoned"
    end
  end

  def remove_old_abandoned_carts
    Cart.where('abandoned_at < ?', 7.days.ago)
        .find_each do |cart|
      cart.destroy
      Rails.logger.info "Cart #{cart.id} removed (abandoned for 7+ days)"
    end
  end
end
