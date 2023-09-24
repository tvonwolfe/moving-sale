# frozen_string_literal: true

class Listing < ApplicationRecord
  has_many_attached :images

  belongs_to :category

  MAX_DESCRIPTION_LENGTH = 10_000

  validates :title, presence: true
  validates :price, numericality: true, presence: true
  validates :is_sold, inclusion: { in: [true, false] }
  validates :is_published, inclusion: { in: [true, false] }
  validates :description, length: { maximum: MAX_DESCRIPTION_LENGTH }

  default_scope -> { where(is_published: true).order(is_sold: :asc, price: :desc) }

  scope :sold, -> { where(is_sold: true) }
  scope :published, -> { where(is_published: true) }

  accepts_nested_attributes_for :category

  def formatted_price
    Money.from_amount(price, :eur).format
  end

  def sold?
    is_sold
  end

  def published?
    is_published
  end

  def html_description
    CommonMarker.render_html(description) if description.present?
  end
end
