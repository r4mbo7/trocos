require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as(@user)
  end

  test "requires authentication" do
    sign_out
    get root_path
    assert_redirected_to new_session_path
  end

  test "show displays profile info" do
    @user.update!(bio: "My bio text", external_profile_url: "https://example.com")
    get root_path
    assert_response :success
    assert_select "h2", @user.name
    assert_select "p", /My bio text/
    assert_select "a[href='https://example.com']"
  end

  test "show displays empty profile prompts when bio and link are blank" do
    @user.update!(bio: nil, external_profile_url: nil)
    get root_path
    assert_response :success
    assert_select "a[href='#{edit_profile_path}']"
  end

  test "show displays dashboard stats" do
    get root_path
    assert_response :success
    assert_select ".box.has-text-centered", count: 3
  end

  test "show displays browse listings button" do
    get root_path
    assert_response :success
    assert_select "a[href='#{listings_path}'].button.is-primary"
  end

  test "show displays edit profile link" do
    get root_path
    assert_response :success
    assert_select "a[href='#{edit_profile_path}']"
  end

  test "navbar shows My Profile for authenticated users" do
    get root_path
    assert_response :success
    assert_select ".navbar-brand a.navbar-item", text: I18n.t("layouts.navbar.my_profile")
  end

  test "navbar shows TrocOS for unauthenticated users" do
    sign_out
    get new_session_path
    assert_response :success
    assert_select ".navbar-brand a.navbar-item strong", text: "TrocOS"
  end

  test "show displays user listings as cards" do
    listing = listings(:alice_offer)
    get root_path
    assert_response :success
    assert_select ".box", text: /#{listing.title}/
  end

  test "show displays listing management actions" do
    get root_path
    assert_response :success
    assert_select "a[href='#{edit_listing_path(listings(:alice_offer))}']"
  end

  test "show displays new listing button" do
    get root_path
    assert_response :success
    assert_select "a[href='#{new_listing_path}']"
  end

  test "show displays no listings message when user has none" do
    @user.listings.destroy_all
    get root_path
    assert_response :success
    assert_select "p.has-text-grey", text: /#{I18n.t('listings.my_listings.no_listings')}/
  end

  test "navbar does not show My Listings link" do
    get root_path
    assert_response :success
    assert_select ".navbar-item", text: I18n.t("listings.my_listings.title"), count: 0
  end
end
