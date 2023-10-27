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

  default_scope -> { order(is_sold: :asc, price: :desc) }

  scope :sold, -> { where(is_sold: true) }
  scope :published, -> { where(is_published: true) }

  accepts_nested_attributes_for :category

  %i[price strikethrough_price].each do |price_attr|
    define_method("formatted_#{price_attr}".to_sym) do
      value = public_send(price_attr)
      (value && Money.from_amount(value, :eur).format).to_s
    end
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
