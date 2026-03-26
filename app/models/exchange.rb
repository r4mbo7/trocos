class Exchange < ApplicationRecord
  belongs_to :provider, class_name: "User"
  belongs_to :receiver, class_name: "User"
  belongs_to :listing, optional: true
  belongs_to :created_by, class_name: "User"

  enum :status, {
    pending: 0,
    provider_confirmed: 1,
    receiver_confirmed: 2,
    completed: 3,
    cancelled: 4
  }

  validates :hours, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 24 }

  def minutes
    (hours * 60).round if hours
  end

  def minutes=(val)
    self.hours = val.to_f / 60 if val.present?
  end
  validate :provider_and_receiver_differ
  validate :creator_must_be_participant

  scope :involving, ->(user) {
    where("provider_id = ? OR receiver_id = ?", user.id, user.id)
  }

  scope :pending_for, ->(user) {
    involving(user).where(status: [ :pending, :provider_confirmed, :receiver_confirmed ])
  }

  scope :recent, -> { order(created_at: :desc) }

  def confirm_by(user)
    raise "User is not a party to this exchange" unless party?(user)
    raise "Exchange is not confirmable" unless confirmable?

    new_status = if user.id == provider_id
      receiver_confirmed? ? :completed : :provider_confirmed
    else
      provider_confirmed? ? :completed : :receiver_confirmed
    end

    if new_status == :completed
      receiver_account = DoubleEntry.account(:time_balance, scope: receiver)
      provider_account = DoubleEntry.account(:time_balance, scope: provider)

      DoubleEntry.lock_accounts(receiver_account, provider_account) do
        lock!
        attrs = confirmation_attrs(user, new_status)
        update!(attrs)

        transfer_time_balance!
      end
    else
      with_lock do
        attrs = confirmation_attrs(user, new_status)
        update!(attrs)
      end
    end
  end

  def cancel_by(user)
    raise "User is not a party to this exchange" unless party?(user)
    raise "Exchange cannot be cancelled" if completed? || cancelled?

    update!(status: :cancelled, cancelled_at: Time.current)
  end

  def needs_confirmation_from?(user)
    return false unless confirmable?
    return true if pending?
    return user.id == receiver_id if provider_confirmed?
    return user.id == provider_id if receiver_confirmed?
    false
  end

  def counterparty_for(user)
    user.id == provider_id ? receiver : provider
  end

  private

  def confirmation_attrs(user, new_status)
    attrs = if user.id == provider_id
      { status: new_status, confirmed_by_provider_at: Time.current }
    else
      { status: new_status, confirmed_by_receiver_at: Time.current }
    end
    attrs[:completed_at] = Time.current if new_status == :completed
    attrs
  end

  def party?(user)
    user.id == provider_id || user.id == receiver_id
  end

  def confirmable?
    pending? || provider_confirmed? || receiver_confirmed?
  end

  def provider_and_receiver_differ
    if provider_id.present? && provider_id == receiver_id
      errors.add(:base, "Provider and receiver must be different people")
    end
  end

  def creator_must_be_participant
    return unless created_by_id.present?
    unless created_by_id == provider_id || created_by_id == receiver_id
      errors.add(:base, "You must be a participant in this exchange")
    end
  end

  def transfer_time_balance!
    return if DoubleEntry::Line.where("metadata ->> 'exchange_id' = ?", id.to_s).exists?

    amount_in_cents = (hours * 100).round(0).to_i

    DoubleEntry.transfer(
      Money.new(amount_in_cents),
      from: DoubleEntry.account(:time_balance, scope: receiver),
      to: DoubleEntry.account(:time_balance, scope: provider),
      code: :exchange,
      metadata: { exchange_id: id }
    )
  end
end
