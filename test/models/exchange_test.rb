require "test_helper"

class ExchangeTest < ActiveSupport::TestCase
  test "minutes getter converts hours to minutes" do
    exchange = Exchange.new(hours: 1.5)
    assert_equal 90, exchange.minutes
  end

  test "minutes setter converts minutes to hours" do
    exchange = Exchange.new
    exchange.minutes = 45
    assert_in_delta 0.75, exchange.hours
  end

  test "minutes getter returns nil when hours is nil" do
    exchange = Exchange.new
    assert_nil exchange.minutes
  end

  test "validates hours maximum of 24" do
    exchange = Exchange.new(hours: 25, provider: users(:one), receiver: users(:two), created_by: users(:one))
    assert_not exchange.valid?
    assert exchange.errors[:hours].any?
  end

  test "validates hours at boundary of 24" do
    exchange = Exchange.new(hours: 24, provider: users(:one), receiver: users(:two), created_by: users(:one))
    assert exchange.valid?
  end

  test "validates provider and receiver must differ" do
    exchange = Exchange.new(hours: 1, provider: users(:one), receiver: users(:one), created_by: users(:one))
    assert_not exchange.valid?
    assert exchange.errors[:base].any?
  end

  test "validates creator must be participant" do
    exchange = Exchange.new(hours: 1, provider: users(:one), receiver: users(:two), created_by: users(:admin))
    assert_not exchange.valid?
    assert exchange.errors[:base].any?
  end
end

class ExchangeConfirmByTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    @alice = users(:one)
    @bob = users(:two)
    @exchange = Exchange.create!(
      provider: @alice,
      receiver: @bob,
      created_by: @alice,
      hours: 1.0,
      status: :pending
    )
  end

  teardown do
    DoubleEntry::Line.delete_all
    DoubleEntry::AccountBalance.delete_all
    Exchange.where.not(id: exchanges(:pending_exchange).id).delete_all
  end

  test "confirm_by provider moves to provider_confirmed" do
    @exchange.confirm_by(@alice)
    assert_equal "provider_confirmed", @exchange.reload.status
    assert_not_nil @exchange.confirmed_by_provider_at
  end

  test "confirm_by receiver moves to receiver_confirmed" do
    @exchange.confirm_by(@bob)
    assert_equal "receiver_confirmed", @exchange.reload.status
    assert_not_nil @exchange.confirmed_by_receiver_at
  end

  test "dual confirmation completes exchange" do
    @exchange.confirm_by(@alice)
    @exchange.confirm_by(@bob)
    assert @exchange.reload.completed?
    assert_not_nil @exchange.completed_at
  end

  test "dual confirmation transfers time balance" do
    @exchange.confirm_by(@alice)
    @exchange.confirm_by(@bob)

    provider_balance = DoubleEntry.account(:time_balance, scope: @alice).balance
    receiver_balance = DoubleEntry.account(:time_balance, scope: @bob).balance

    assert_equal 100, provider_balance.cents
    assert_equal(-100, receiver_balance.cents)
  end

  test "confirm_by non-participant raises" do
    assert_raises(RuntimeError, "User is not a party to this exchange") do
      @exchange.confirm_by(users(:admin))
    end
  end

  test "confirm_by on completed exchange raises" do
    @exchange.confirm_by(@alice)
    @exchange.confirm_by(@bob)
    assert @exchange.completed?

    assert_raises(RuntimeError, "Exchange is not confirmable") do
      @exchange.confirm_by(@alice)
    end
  end
end

class ExchangeCancelByTest < ActiveSupport::TestCase
  setup do
    @alice = users(:one)
    @bob = users(:two)
    @exchange = Exchange.create!(
      provider: @alice,
      receiver: @bob,
      created_by: @alice,
      hours: 1.0,
      status: :pending
    )
  end

  test "cancel_by participant cancels exchange" do
    @exchange.cancel_by(@alice)
    assert @exchange.reload.cancelled?
    assert_not_nil @exchange.cancelled_at
  end

  test "cancel_by non-participant raises" do
    assert_raises(RuntimeError, "User is not a party to this exchange") do
      @exchange.cancel_by(users(:admin))
    end
  end

  test "cancel_by on completed exchange raises" do
    @exchange.update!(status: :completed, completed_at: Time.current)
    assert_raises(RuntimeError, "Exchange cannot be cancelled") do
      @exchange.cancel_by(@alice)
    end
  end

  test "cancel_by on already cancelled exchange raises" do
    @exchange.update!(status: :cancelled, cancelled_at: Time.current)
    assert_raises(RuntimeError, "Exchange cannot be cancelled") do
      @exchange.cancel_by(@alice)
    end
  end
end
