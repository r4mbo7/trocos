require "test_helper"

class ListingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:one)
    @bob = users(:two)
    @alice_listing = listings(:alice_offer)
    sign_in_as(@alice)
  end

  test "non-owner cannot edit listing" do
    sign_in_as(@bob)
    get edit_listing_path(@alice_listing)
    assert_redirected_to listings_path
  end

  test "non-owner cannot update listing" do
    sign_in_as(@bob)
    patch listing_path(@alice_listing), params: { listing: { title: "Hacked" } }
    assert_redirected_to listings_path
    assert_equal "Rails Development", @alice_listing.reload.title
  end

  test "non-owner cannot destroy listing" do
    sign_in_as(@bob)
    assert_no_difference("Listing.count") do
      delete listing_path(@alice_listing)
    end
    assert_redirected_to listings_path
  end

  test "owner can update their listing" do
    patch listing_path(@alice_listing), params: { listing: { title: "Updated Title" } }
    assert_redirected_to root_path
    assert_equal "Updated Title", @alice_listing.reload.title
  end

  test "owner can destroy their listing" do
    assert_difference("Listing.count", -1) do
      delete listing_path(@alice_listing)
    end
    assert_redirected_to root_path
  end
end
