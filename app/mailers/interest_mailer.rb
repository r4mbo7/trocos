class InterestMailer < ApplicationMailer
  def new_interest(interest)
    @interest = interest
    @listing = interest.listing
    @interested_user = interest.user
    @recipient = @listing.user

    I18n.with_locale(@recipient.locale) do
      mail(
        to: @recipient.email_address,
        subject: t("interest_mailer.new_interest.subject", title: @listing.title)
      )
    end
  end
end
