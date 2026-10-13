# frozen_string_literal: true

# Timeless seed — mirrors the SolidStart app's seedFromJSON + migrateInventoryMetadata.
# Loads db/seeds/cars.json and populates cars, repair_items, listing_media,
# sources, listing_observations, and materialized market_stats.

require "json"
require "time"

SEED_PATH = Rails.root.join("db/seeds/cars.json")

def source_key_from(name)
  key = (name || "").downcase.strip.gsub(/[^a-z0-9]+/, "-")
  key.gsub(/\A-+|-+\z/, "").presence || "unknown"
end

def seed!
  cars = JSON.parse(File.read(SEED_PATH))

  Car.delete_all
  RepairItem.delete_all
  ListingMedium.delete_all
  Source.delete_all
  ListingObservation.delete_all
  MarketStat.delete_all

  now = Time.now.utc.iso8601
  sources_seen = {}

  cars.each do |c|
    Car.create!(
      id: c["id"],
      make: c["make"],
      model: c["model"],
      trim: c["trim"],
      year: c["year"],
      mileage_km: c["mileage_km"],
      price_czk: c["price_czk"],
      fuel: c["fuel"],
      transmission: c["transmission"],
      body_type: c["body_type"],
      exterior_color: c["exterior_color"],
      image_url: c["image_url"],
      longevity_score: c["longevity_score"],
      avg_annual_repair_czk: c["avg_annual_repair_czk"],
      timeless: c["timeless"] == true,
      timeless_note: c["timeless_note"],
      location_name: c["location_name"],
      scraped_at: c["scraped_at"] || now,
      source_url: c["source_url"],
      source_name: c["source_name"],
      lat: c["lat"],
      lng: c["lng"],
    )

    Array(c["common_failures"]).each do |f|
      RepairItem.create!(
        car_id: c["id"],
        part: f["part"],
        category: f["category"],
        trigger_km: f["trigger_km"],
        cost_czk: f["cost_czk"],
        labor_hours: f["labor_hours"],
        difficulty: f["difficulty"] == "diy" ? "DIY" : f["difficulty"],
        source_urls: f["source_urls"].to_json,
        cost_trend: f["cost_trend"],
        aftermarket_cost_czk: f["aftermarket_cost_czk"],
        used_cost_czk: f["used_cost_czk"],
        citation_notes: f["citation_notes"],
      )
    end

    Array(c["media"]).each do |m|
      ListingMedium.create!(
        car_id: c["id"],
        source_key: source_key_from(c["source_name"]),
        media_url: m["media_url"],
        media_type: m["media_type"] || "image",
        provenance: m["provenance"] || "advert",
        status: m["status"] || "unverified",
        position: m["position"] || 0,
      )
    end

    # Source registry + observation (mirrors migrateInventoryMetadata).
    skey = source_key_from(c["source_name"])
    unless sources_seen.key?(skey)
      sources_seen[skey] = c["source_name"]
      Source.create!(
        id: skey,
        name: c["source_name"],
        access_mode: "manual",
        countries: "[]",
        enabled: false,
        configured_at: now,
      )
    end

    ListingObservation.create!(
      car_id: c["id"],
      source_key: skey,
      observed_at: c["scraped_at"] || now,
      last_seen_at: c["scraped_at"] || now,
      availability: "available",
    )
  end

  # Materialize market_stats per (make, model, year).
  grouped = Car.all.group_by { |car| [car.make, car.model, car.year] }
  grouped.each do |(make, model, year), rows|
    prices = rows.map(&:price_czk)
    MarketStat.create!(
      make: make,
      model: model,
      year: year,
      avg_price_czk: (prices.sum.to_f / prices.size).round,
      min_price_czk: prices.min,
      max_price_czk: prices.max,
      total_listings: rows.size,
      computed_at: now,
    )
  end

  puts "Seeded #{Car.count} cars, #{RepairItem.count} repair items, " \
       "#{ListingMedium.count} media, #{Source.count} sources, " \
       "#{MarketStat.count} market stats."
end

seed!
