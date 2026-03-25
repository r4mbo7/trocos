# Preview all emails at http://localhost:3000/rails/mailers/exchange_mailer
class ExchangeMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/exchange_mailer/pending_confirmation
  def pending_confirmation
    exchange = Exchange.first
    ExchangeMailer.pending_confirmation(exchange, exchange.receiver)
  end

  # Preview this email at http://localhost:3000/rails/mailers/exchange_mailer/completed
  def completed
    exchange = Exchange.first
    ExchangeMailer.completed(exchange, exchange.receiver)
  end
end
