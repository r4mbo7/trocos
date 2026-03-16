class InterestNotificationJob < ApplicationJob
  queue_as :default

  def perform(interest)
    return unless interest.active?

    InterestMailer.new_interest(interest).deliver_later
  end
end
