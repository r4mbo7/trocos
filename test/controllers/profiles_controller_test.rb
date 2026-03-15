require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as(@user)
  end

  test "edit requires authentication" do
    sign_out
    get edit_profile_path
    assert_redirected_to new_session_path
  end

  test "edit" do
    get edit_profile_path
    assert_response :success
  end

  test "update name" do
    patch profile_path, params: { user: { name: "New Name", email_address: @user.email_address } }
    assert_redirected_to edit_profile_path

    @user.reload
    assert_equal "New Name", @user.name
  end

  test "update email" do
    patch profile_path, params: { user: { name: @user.name, email_address: "updated@example.com" } }
    assert_redirected_to edit_profile_path

    @user.reload
    assert_equal "updated@example.com", @user.email_address
  end

  test "update password" do
    patch profile_path, params: {
      user: { name: @user.name, email_address: @user.email_address, password: "newpassword", password_confirmation: "newpassword" }
    }
    assert_redirected_to edit_profile_path

    @user.reload
    assert @user.authenticate("newpassword")
  end

  test "update without password keeps current password" do
    patch profile_path, params: { user: { name: "Updated", email_address: @user.email_address } }
    assert_redirected_to edit_profile_path

    @user.reload
    assert @user.authenticate("password")
  end

  test "update bio and link" do
    patch profile_path, params: {
      user: { name: @user.name, email_address: @user.email_address, bio: "Hello world", external_profile_url: "https://example.com" }
    }
    assert_redirected_to edit_profile_path

    @user.reload
    assert_equal "Hello world", @user.bio
    assert_equal "https://example.com", @user.external_profile_url
  end

  test "update theme" do
    patch profile_path, params: {
      user: { name: @user.name, email_address: @user.email_address, theme: "dark" }
    }
    assert_redirected_to edit_profile_path

    @user.reload
    assert_equal "dark", @user.theme
  end

  test "update with invalid params" do
    patch profile_path, params: { user: { name: "", email_address: @user.email_address } }
    assert_response :unprocessable_entity
  end

  test "update with mismatched password confirmation" do
    patch profile_path, params: {
      user: { name: @user.name, email_address: @user.email_address, password: "newpass", password_confirmation: "wrong" }
    }
    assert_response :unprocessable_entity
  end

  test "destroy deactivates account and signs out" do
    assert_no_difference("User.count") do
      delete profile_path
    end

    assert_redirected_to root_path
    @user.reload
    assert_not @user.active?
    assert_equal 0, @user.sessions.count
  end
end
