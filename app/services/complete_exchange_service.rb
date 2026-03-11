class CompleteExchangeService
  def self.call(exchange)
    raise "Exchange is not completed" unless exchange.completed?

    # Idempotency guard: skip if a transfer for this exchange already exists
    return if DoubleEntry::Line.where("metadata ->> 'exchange_id' = ?", exchange.id.to_s).exists?

    amount_in_cents = (exchange.hours * 100).to_i

    DoubleEntry.transfer(
      Money.new(amount_in_cents),
      from: DoubleEntry.account(:time_balance, scope: exchange.receiver),
      to: DoubleEntry.account(:time_balance, scope: exchange.provider),
      code: :exchange,
      metadata: { exchange_id: exchange.id }
    )
  end
end
