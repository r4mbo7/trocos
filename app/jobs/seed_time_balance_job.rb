class SeedTimeBalanceJob < ApplicationJob
  queue_as :default

  def perform(user)
    SeedTimeBalance.call(user)
  end
end
