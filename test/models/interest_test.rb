require "test_helper"

class InterestTest < ActiveSupport::TestCase
  setup do
    @alice = users(:one)
    @bob = users(:two)
    @alice_offer = listings(:alice_offer)
    @bob_request = listings(:bob_request)
  end

  test "valid interest" do
    interest = Interest.new(user: @bob, listing: @alice_offer)
    # Remove existing fixture to avoid uniqueness conflict
    Interest.where(user: @bob, listing: @alice_offer).delete_all
    assert interest.valid?
  end

  test "cannot express interest in own listing" do
    interest = Interest.new(user: @alice, listing: @alice_offer)
    assert_not interest.valid?
    assert interest.errors[:base].any?
  end

  test "uniqueness of user per listing" do
    # Fixture already has bob interested in alice_offer
    duplicate = Interest.new(user: @bob, listing: @alice_offer)
    assert_not duplicate.valid?
    assert duplicate.errors[:user_id].any?
  end

  test "message length validation" do
    interest = Interest.new(user: @alice, listing: @bob_request, message: "a" * 2001)
    assert_not interest.valid?
    assert interest.errors[:message].any?
  end

  test "message within limit is valid" do
    Interest.where(user: @alice, listing: @bob_request).delete_all
    interest = Interest.new(user: @alice, listing: @bob_request, message: "a" * 2000)
    assert interest.valid?
  end

  test "listing must be active on creation" do
    inactive_listing = listings(:alice_offer)
    inactive_listing.update_column(:active, false)

    interest = Interest.new(user: @bob, listing: inactive_listing)
    assert_not interest.valid?
    assert interest.errors[:base].any?
  end

  test "status enum" do
    interest = interests(:bob_interested_in_alice_offer)
    assert interest.active?

    interest.withdrawn!
    assert interest.withdrawn?

    interest.dismissed!
    assert interest.dismissed?
  end

  test "active scope returns only active interests" do
    interest = interests(:bob_interested_in_alice_offer)
    assert_includes Interest.active, interest

    interest.withdrawn!
    assert_not_includes Interest.active, interest
  end
end
