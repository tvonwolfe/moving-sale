# frozen_string_literal: true

class Category < ApplicationRecord
  has_many :listings

  validates :name, presence: true

  def to_param
    name
  end
end
