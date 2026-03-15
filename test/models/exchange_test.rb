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
end
