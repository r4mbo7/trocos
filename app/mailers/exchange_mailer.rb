class ExchangeMailer < ApplicationMailer
  def pending_confirmation(exchange, recipient)
    @exchange = exchange
    @recipient = recipient
    @counterparty = exchange.counterparty_for(recipient)

    mail(
      to: recipient.email_address,
      subject: "Exchange pending your confirmation"
    )
  end

  def completed(exchange, recipient)
    @exchange = exchange
    @recipient = recipient

    mail(
      to: recipient.email_address,
      subject: "Exchange completed"
    )
  end
end
