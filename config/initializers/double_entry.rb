require "double_entry"

DoubleEntry.configure do |config|
  config.json_metadata = true

  config.define_accounts do |accounts|
    user_scope = ->(user) do
      raise "Expected User, got #{user.class}" unless user.is_a?(User)
      user.id
    end

    accounts.define(identifier: :time_balance, scope_identifier: user_scope)
    accounts.define(identifier: :community_reserve)
  end

  config.define_transfers do |transfers|
    transfers.define(from: :time_balance, to: :time_balance, code: :exchange)
    transfers.define(from: :community_reserve, to: :time_balance, code: :seed_credit)
  end
end
