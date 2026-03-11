class ExchangeNotificationJob < ApplicationJob
  queue_as :default

  def perform(exchange)
    return if exchange.completed? || exchange.cancelled?

    # Notify the party who needs to confirm
    if exchange.provider_confirmed?
      ExchangeMailer.pending_confirmation(exchange, exchange.receiver).deliver_later
    elsif exchange.receiver_confirmed?
      ExchangeMailer.pending_confirmation(exchange, exchange.provider).deliver_later
    end
  end
end
