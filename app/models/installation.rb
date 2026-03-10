class Installation < ApplicationRecord
  validates :site_name, presence: true
  validates :seed_balance, presence: true, numericality: { greater_than_or_equal_to: 0 }

  def self.instance
    first_or_create!
  end
end
