require "test_helper"

class InterestsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:one)
    @bob = users(:two)
    @alice_offer = listings(:alice_offer)
    @bob_request = listings(:bob_request)
    sign_in_as(@bob)
  end

  test "new" do
    get new_listing_interest_path(@alice_offer)
    assert_response :success
  end

  test "create with message" do
    Interest.where(user: @bob, listing: @alice_offer).delete_all

    assert_difference("Interest.count") do
      post listing_interests_path(@alice_offer), params: {
        interest: { message: "I'd love to help!" }
      }
    end

    interest = Interest.last
    assert_equal @bob.id, interest.user_id
    assert_equal @alice_offer.id, interest.listing_id
    assert_equal "I'd love to help!", interest.message
    assert interest.active?
    assert_redirected_to listings_path
  end

  test "create without message (ask to be contacted)" do
    Interest.where(user: @bob, listing: @alice_offer).delete_all

    assert_difference("Interest.count") do
      post listing_interests_path(@alice_offer), params: {
        interest: { message: "" }
      }
    end

    interest = Interest.last
    assert_nil interest.message.presence
    assert_redirected_to listings_path
  end

  test "create enqueues notification job" do
    Interest.where(user: @bob, listing: @alice_offer).delete_all

    assert_enqueued_with(job: InterestNotificationJob) do
      post listing_interests_path(@alice_offer), params: {
        interest: { message: "Hello" }
      }
    end
  end

  test "cannot express interest in own listing" do
    sign_in_as(@alice)

    assert_no_difference("Interest.count") do
      post listing_interests_path(@alice_offer), params: {
        interest: { message: "My own listing" }
      }
    end
    assert_response :unprocessable_entity
  end

  test "duplicate interest redirects with notice" do
    # Fixture already has bob interested in alice_offer
    assert_no_difference("Interest.count") do
      post listing_interests_path(@alice_offer), params: {
        interest: { message: "Again" }
      }
    end
    assert_redirected_to listings_path
  end

  test "re-express interest after withdrawal" do
    interest = interests(:bob_interested_in_alice_offer)
    interest.withdrawn!

    assert_no_difference("Interest.count") do
      post listing_interests_path(@alice_offer), params: {
        interest: { message: "I'm back!" }
      }
    end

    interest.reload
    assert interest.active?
    assert_equal "I'm back!", interest.message
    assert_redirected_to listings_path
  end

  test "withdraw" do
    interest = interests(:bob_interested_in_alice_offer)

    patch withdraw_interest_path(interest)
    assert interest.reload.withdrawn?
    assert_redirected_to root_path
  end

  test "dismiss by listing author" do
    interest = interests(:bob_interested_in_alice_offer)
    sign_in_as(@alice)

    patch dismiss_interest_path(interest)
    assert interest.reload.dismissed?
    assert_redirected_to my_listings_path
  end

  test "dismiss by non-author is rejected" do
    interest = interests(:bob_interested_in_alice_offer)
    sign_in_as(@bob)

    patch dismiss_interest_path(interest)
    assert_response :not_found
  end

  test "cannot create interest on inactive listing" do
    @alice_offer.update_column(:active, false)

    post listing_interests_path(@alice_offer), params: {
      interest: { message: "Hello" }
    }
    assert_response :not_found
  end
end
