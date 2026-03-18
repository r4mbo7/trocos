class Category < ApplicationRecord
  has_and_belongs_to_many :listings

  validates :name, presence: true, uniqueness: true

  scope :ordered, -> { order(:position, :name) }
end
