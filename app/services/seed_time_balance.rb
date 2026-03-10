class SeedTimeBalance
  def self.call(user)
    seed_amount = Installation.instance.seed_balance
    return if seed_amount.zero?

    # Convert hours to cents for double_entry (stores as integer cents)
    amount_in_cents = (seed_amount * 100).to_i

    DoubleEntry.transfer(
      Money.new(amount_in_cents),
      from: DoubleEntry.account(:community_reserve),
      to: DoubleEntry.account(:time_balance, scope: user),
      code: :seed_credit,
      metadata: { reason: "initial_seed" }
    )
  end
end
