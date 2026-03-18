class Listing < ApplicationRecord
  belongs_to :user
  has_and_belongs_to_many :categories

  has_many :interests, dependent: :destroy

  enum :kind, { offer: 0, request: 1 }

  validates :title, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 2000 }
  validates :kind, presence: true

  scope :active, -> { where(active: true) }
  scope :offers, -> { where(kind: :offer) }
  scope :requests, -> { where(kind: :request) }
  scope :recent, -> { order(created_at: :desc) }
end
