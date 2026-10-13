# frozen_string_literal: true

class Shop < ApplicationRecord
  self.primary_key = "id"

  TYPES = %w[dealer repair parts].freeze

  validates :shop_type, inclusion: { in: TYPES }

  default_scope { order(:name) }

  scope :by_type, ->(type) { where(shop_type: type) if type.present? }

  def hours_list
    JSON.parse(hours_json.presence || "[]")
  rescue JSON::ParserError
    []
  end

  def photos_list
    JSON.parse(photos_json.presence || "[]")
  rescue JSON::ParserError
    []
  end

  def reviews_list
    JSON.parse(reviews_json.presence || "[]")
  rescue JSON::ParserError
    []
  end

  def brand_specialties_list
    JSON.parse(brand_specialties.presence || "[]")
  rescue JSON::ParserError
    []
  end

  def services_list
    JSON.parse(services_json.presence || "[]")
  rescue JSON::ParserError
    []
  end
end
