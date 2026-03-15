require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  self.use_transactional_tests = false

  teardown do
    User.where(email_address: "new@example.com").destroy_all
  end

  test "new" do
    get new_registration_path
    assert_response :success
  end

  test "create with valid params" do
    assert_difference("User.count") do
      post registration_path, params: {
        user: {
          name: "New User",
          email_address: "new@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "create with invalid params" do
    assert_no_difference("User.count") do
      post registration_path, params: {
        user: {
          name: "",
          email_address: "new@example.com",
          password: "password123",
          password_confirmation: "wrong"
        }
      }
    end
    assert_response :unprocessable_entity
  end
end
