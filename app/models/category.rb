class Category < ApplicationRecord
  has_many :listings, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true

  scope :ordered, -> { order(:position, :name) }
end
