require "test_helper"

class Admin::MembersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @alice = users(:one)
    sign_in_as(@admin)
  end

  test "index requires admin" do
    sign_in_as(@alice)
    get admin_members_path
    assert_redirected_to root_path
  end

  test "index renders for admin" do
    get admin_members_path
    assert_response :success
  end

  test "deactivate sets user inactive" do
    patch deactivate_admin_member_path(@alice)
    assert_not @alice.reload.active?
    assert_redirected_to admin_members_path
  end

  test "deactivate cancels pending exchanges" do
    exchange = Exchange.create!(
      provider: @alice, receiver: users(:two), created_by: @alice,
      hours: 1.0, status: :pending
    )

    patch deactivate_admin_member_path(@alice)
    assert_equal "cancelled", exchange.reload.status
    assert_not_nil exchange.cancelled_at
  end

  test "deactivate does not cancel completed exchanges" do
    exchange = Exchange.create!(
      provider: @alice, receiver: users(:two), created_by: @alice,
      hours: 1.0, status: :completed, completed_at: Time.current
    )

    patch deactivate_admin_member_path(@alice)
    assert_equal "completed", exchange.reload.status
  end

  test "admin cannot deactivate themselves" do
    patch deactivate_admin_member_path(@admin)
    assert @admin.reload.active?
    assert_redirected_to admin_members_path
  end

  test "reactivate sets user active" do
    @alice.update!(active: false)
    patch reactivate_admin_member_path(@alice)
    assert @alice.reload.active?
    assert_redirected_to admin_members_path
  end
end
