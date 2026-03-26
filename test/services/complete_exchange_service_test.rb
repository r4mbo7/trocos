require "test_helper"

class CompleteExchangeServiceTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    @alice = users(:one)
    @bob = users(:two)
    @exchange = Exchange.create!(
      provider: @alice,
      receiver: @bob,
      created_by: @alice,
      hours: 2.0,
      status: :completed,
      completed_at: Time.current
    )
  end

  teardown do
    DoubleEntry::Line.delete_all
    DoubleEntry::AccountBalance.delete_all
    Exchange.where.not(id: exchanges(:pending_exchange).id).delete_all
  end

  test "transfers balance from receiver to provider" do
    CompleteExchangeService.call(@exchange)

    provider_balance = DoubleEntry.account(:time_balance, scope: @alice).balance
    receiver_balance = DoubleEntry.account(:time_balance, scope: @bob).balance

    assert_equal 200, provider_balance.cents
    assert_equal(-200, receiver_balance.cents)
  end

  test "raises if exchange is not completed" do
    @exchange.update_column(:status, Exchange.statuses[:pending])
    assert_raises(RuntimeError, "Exchange is not completed") do
      CompleteExchangeService.call(@exchange.reload)
    end
  end

  test "idempotent — does not double transfer" do
    CompleteExchangeService.call(@exchange)
    CompleteExchangeService.call(@exchange)

    provider_balance = DoubleEntry.account(:time_balance, scope: @alice).balance
    assert_equal 200, provider_balance.cents
  end
end
