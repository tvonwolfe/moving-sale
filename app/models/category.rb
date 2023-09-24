# frozen_string_literal: true

class Category < ApplicationRecord
  has_many :listings, dependent: :destroy

  validates :name, presence: true

  default_scope -> { order(name: :asc) }

  scope :empty, -> { where.missing(:listings) }

  def to_param
    name.parameterize
  end

  def empty?
    listings.count.zero?
  end
end
