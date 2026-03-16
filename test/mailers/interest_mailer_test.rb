require "test_helper"

class InterestMailerTest < ActionMailer::TestCase
  setup do
    @interest = interests(:bob_interested_in_alice_offer)
  end

  test "new_interest with message" do
    email = InterestMailer.new_interest(@interest)

    assert_equal [ @interest.listing.user.email_address ], email.to
    assert_includes email.subject, @interest.listing.title
    assert_includes email.body.encoded, @interest.user.name
    assert_includes email.body.encoded, ERB::Util.html_escape(@interest.message)
    assert_includes email.body.encoded, @interest.user.email_address
  end

  test "new_interest without message" do
    @interest.message = nil
    email = InterestMailer.new_interest(@interest)

    assert_equal [ @interest.listing.user.email_address ], email.to
    assert_includes email.body.encoded, @interest.user.name
    assert_includes email.body.encoded, @interest.user.email_address
  end

  test "email is sent in recipient locale" do
    @interest.listing.user.update!(locale: "fr")
    email = InterestMailer.new_interest(@interest)

    assert_includes email.subject, "intéressé"
  end
end
