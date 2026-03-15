require "test_helper"

class ExchangesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:one)
    @bob = users(:two)
    sign_in_as(@alice)
  end

  test "index" do
    get exchanges_path
    assert_response :success
  end

  test "new" do
    get new_exchange_path
    assert_response :success
  end

  test "create" do
    assert_difference("Exchange.count") do
      post exchanges_path, params: {
        exchange: {
          provider_id: @alice.id,
          receiver_id: @bob.id,
          minutes: 120,
          description: "Rails help"
        }
      }
    end
    exchange = Exchange.last
    assert_equal "provider_confirmed", exchange.status
    assert_in_delta 2.0, exchange.hours
    assert_redirected_to exchanges_path
  end

  test "create enqueues notification job" do
    assert_enqueued_with(job: ExchangeNotificationJob) do
      post exchanges_path, params: {
        exchange: {
          provider_id: @alice.id,
          receiver_id: @bob.id,
          minutes: 60,
          description: "Test"
        }
      }
    end
  end

  test "create prevents self-exchange" do
    assert_no_difference("Exchange.count") do
      post exchanges_path, params: {
        exchange: {
          provider_id: @alice.id,
          receiver_id: @alice.id,
          minutes: 60,
          description: "Self exchange"
        }
      }
    end
    assert_response :unprocessable_entity
  end
end

class ExchangesConfirmControllerTest < ActionDispatch::IntegrationTest
  # DoubleEntry.lock_accounts requires outermost transaction, incompatible with transactional fixtures
  self.use_transactional_tests = false

  setup do
    @alice = users(:one)
    @bob = users(:two)
  end

  teardown do
    Exchange.where.not(id: exchanges(:pending_exchange).id).delete_all
  end

  test "confirm completion enqueues completed emails" do
    exchange = exchanges(:pending_exchange)

    sign_in_as(@bob)
    patch confirm_exchange_path(exchange)

    assert exchange.reload.completed?
    assert_enqueued_emails 2
  end
end
