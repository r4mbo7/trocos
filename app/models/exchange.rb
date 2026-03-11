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

  validates :hours, presence: true, numericality: { greater_than: 0 }
  validate :provider_and_receiver_differ

  scope :pending_for, ->(user) {
    where(status: [ :pending, :provider_confirmed, :receiver_confirmed ])
      .where("provider_id = ? OR receiver_id = ?", user.id, user.id)
  }

  scope :involving, ->(user) {
    where("provider_id = ? OR receiver_id = ?", user.id, user.id)
  }

  scope :recent, -> { order(created_at: :desc) }

  def confirm_by(user)
    raise "User is not a party to this exchange" unless party?(user)
    raise "Exchange is not confirmable" unless confirmable?

    if user.id == provider_id
      update!(status: receiver_confirmed? ? :completed : :provider_confirmed,
              confirmed_by_provider_at: Time.current)
    elsif user.id == receiver_id
      update!(status: provider_confirmed? ? :completed : :receiver_confirmed,
              confirmed_by_receiver_at: Time.current)
    end

    if completed?
      self.completed_at = Time.current
      save!
      CompleteExchangeService.call(self)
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
end
