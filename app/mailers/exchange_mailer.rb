class ExchangeMailer < ApplicationMailer
  helper :application
  def pending_confirmation(exchange, recipient)
    @exchange = exchange
    @recipient = recipient
    @counterparty = exchange.counterparty_for(recipient)

    I18n.with_locale(recipient.locale) do
      mail(
        to: recipient.email_address,
        subject: t("exchange_mailer.pending_confirmation.subject")
      )
    end
  end

  def completed(exchange, recipient)
    @exchange = exchange
    @recipient = recipient

    I18n.with_locale(recipient.locale) do
      mail(
        to: recipient.email_address,
        subject: t("exchange_mailer.completed.subject")
      )
    end
  end
end
