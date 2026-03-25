# Preview all emails at http://localhost:3000/rails/mailers/interest_mailer
class InterestMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/interest_mailer/new_interest
  def new_interest
    InterestMailer.new_interest(Interest.first)
  end
end
