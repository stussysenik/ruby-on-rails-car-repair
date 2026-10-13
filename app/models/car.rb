# frozen_string_literal: true

class Car < ApplicationRecord
  self.primary_key = "id"

  has_many :repair_items, foreign_key: :car_id, dependent: :destroy
  has_many :listing_media, foreign_key: :car_id, dependent: :destroy
  has_many :listing_observations, foreign_key: :car_id, dependent: :destroy

  scope :by_make, ->(make) { where(make: make) if make.present? }
  scope :timeless, -> { where(timeless: true) }
  scope :ordered, -> { order(:make, :model, :year) }

  # Cars stream — mirrors the enriched Car shape the SolidStart app builds in
  # loadCars(): attaches media, market stat, source freshness, availability.
  def self.feed
    includes(:repair_items, :listing_media, :listing_observations).order(:make, :model, :year)
  end

  def common_failures
    repair_items.order(:trigger_km)
  end

  def media
    listing_media.order(:position)
  end

  def market
    @market ||= MarketStat.find_by(make: make, model: model, year: year)
  end

  def market_benchmark
    return nil unless market
    market.avg_price_czk
  end

  # Deterministic price-vs-market percentage. Mirrors the original's
  # CRC32-based ±12% variance benchmark — here we use a stable hash derived
  # from the car id so the same car always yields the same benchmark.
  def price_vs_market_pct
    return 0 unless market&.avg_price_czk.to_i.positive?
    ((price_czk - market.avg_price_czk).to_f / market.avg_price_czk * 100).round
  end

  def primary_image
    advert = listing_media.detect { |m| m.provenance == "advert" && m.status != "blocked" }
    advert&.media_url.presence || image_url.presence || listing_media.first&.media_url
  end
end
