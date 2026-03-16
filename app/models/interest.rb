class Interest < ApplicationRecord
  belongs_to :user
  belongs_to :listing

  enum :status, { active: 0, withdrawn: 1, dismissed: 2 }

  validates :user_id, uniqueness: { scope: :listing_id }
  validates :message, length: { maximum: 2000 }
  validate :user_is_not_listing_author
  validate :listing_is_active, on: :create

  scope :active, -> { where(status: :active) }

  private

  def user_is_not_listing_author
    if listing && user_id == listing.user_id
      errors.add(:base, :own_listing)
    end
  end

  def listing_is_active
    if listing && !listing.active?
      errors.add(:base, :listing_inactive)
    end
  end
end
