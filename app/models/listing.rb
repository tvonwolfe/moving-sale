# frozen_string_literal: true

class Listing < ApplicationRecord
  has_many_attached :images

  belongs_to :category

  MAX_DESCRIPTION_LENGTH = 10_000

  validates :title, presence: true
  validates :price, numericality: true, presence: true
  validates :is_sold, inclusion: { in: [true, false] }
  validates :is_published, inclusion: { in: [true, false] }
  validates :description, length: { maximum: MAX_PASSWORD_LENGTH_ALLOWED }
end
