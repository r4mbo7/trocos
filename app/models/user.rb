class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :identities, dependent: :destroy
  has_many :listings, dependent: :destroy
  has_many :provided_exchanges, class_name: "Exchange", foreign_key: :provider_id
  has_many :received_exchanges, class_name: "Exchange", foreign_key: :receiver_id

  enum :role, { member: 0, admin: 1 }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true

  after_create_commit :enqueue_seed_time_balance

  scope :active, -> { where(active: true) }

  def time_balance
    DoubleEntry.account(:time_balance, scope: self).balance.to_f / 100
  end

  def deactivated?
    !active?
  end

  private

  def enqueue_seed_time_balance
    SeedTimeBalanceJob.perform_later(self)
  end
end
