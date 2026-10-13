# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_09_05_000003) do
  create_table "cars", id: :string, force: :cascade do |t|
    t.integer "avg_annual_repair_czk", null: false
    t.string "body_type"
    t.string "exterior_color"
    t.string "fuel", null: false
    t.string "image_url"
    t.float "lat"
    t.float "lng"
    t.string "location_name"
    t.integer "longevity_score", null: false
    t.string "make", null: false
    t.integer "mileage_km", null: false
    t.string "model", null: false
    t.integer "price_czk", null: false
    t.string "scraped_at", null: false
    t.string "source_name"
    t.string "source_url"
    t.boolean "timeless", default: false
    t.string "timeless_note"
    t.string "transmission", null: false
    t.string "trim"
    t.integer "year", null: false
    t.index ["fuel"], name: "index_cars_on_fuel"
    t.index ["make"], name: "index_cars_on_make"
    t.index ["timeless"], name: "index_cars_on_timeless"
    t.index ["transmission"], name: "index_cars_on_transmission"
  end

  create_table "listing_media", force: :cascade do |t|
    t.string "car_id", null: false
    t.string "fetched_at"
    t.string "license_note"
    t.string "media_type", default: "image"
    t.string "media_url", null: false
    t.integer "position", default: 0
    t.string "provenance", default: "advert"
    t.string "source_key"
    t.string "status", default: "unverified"
    t.index ["car_id", "media_url"], name: "index_listing_media_on_car_id_and_media_url", unique: true
    t.index ["car_id"], name: "index_listing_media_on_car_id"
  end

  create_table "listing_observations", force: :cascade do |t|
    t.string "availability", default: "unknown", null: false
    t.string "car_id", null: false
    t.string "last_seen_at", null: false
    t.string "observed_at", null: false
    t.string "raw_ref"
    t.string "source_key", null: false
    t.index ["car_id", "source_key", "observed_at"], name: "index_observations_on_car_source_observed", unique: true
    t.index ["car_id"], name: "index_listing_observations_on_car_id"
    t.index ["source_key"], name: "index_listing_observations_on_source_key"
  end

  create_table "market_stats", force: :cascade do |t|
    t.integer "avg_price_czk"
    t.string "computed_at", null: false
    t.string "make", null: false
    t.integer "max_price_czk"
    t.integer "min_price_czk"
    t.string "model", null: false
    t.integer "total_listings"
    t.integer "year", null: false
    t.index ["make", "model", "year"], name: "index_market_stats_on_make_and_model_and_year", unique: true
  end

  create_table "model_repairs", force: :cascade do |t|
    t.string "category", null: false
    t.integer "cost_czk", null: false
    t.string "cost_trend"
    t.string "difficulty"
    t.string "frequency"
    t.float "labor_hours"
    t.string "model_id", null: false
    t.string "notes"
    t.string "part", null: false
    t.string "source"
    t.integer "trigger_km", null: false
    t.index ["model_id"], name: "index_model_repairs_on_model_id"
  end

  create_table "models", id: :string, force: :cascade do |t|
    t.string "body_type"
    t.string "country_of_origin"
    t.datetime "created_at", null: false
    t.string "data_confidence", default: "medium"
    t.string "data_source", null: false
    t.string "drivetrain"
    t.text "engines_json"
    t.string "generation"
    t.string "generation_code"
    t.string "image_url"
    t.string "induction_type"
    t.text "known_issues_json"
    t.integer "longevity_baseline"
    t.string "make", null: false
    t.string "model", null: false
    t.string "notes"
    t.string "platform"
    t.string "timing_system"
    t.text "transmissions_json"
    t.datetime "updated_at", null: false
    t.integer "weight_kg"
    t.integer "wheelbase_mm"
    t.integer "year_end"
    t.integer "year_start", null: false
    t.index ["make", "model"], name: "index_models_on_make_and_model"
  end

  create_table "repair_items", force: :cascade do |t|
    t.integer "aftermarket_cost_czk"
    t.string "car_id", null: false
    t.string "category", null: false
    t.string "citation_notes"
    t.integer "cost_czk", null: false
    t.string "cost_trend"
    t.string "difficulty"
    t.float "labor_hours"
    t.string "part", null: false
    t.text "source_urls"
    t.integer "trigger_km", null: false
    t.integer "used_cost_czk"
    t.index ["car_id", "part"], name: "index_repair_items_on_car_id_and_part", unique: true
    t.index ["car_id"], name: "index_repair_items_on_car_id"
  end

  create_table "shops", id: :string, force: :cascade do |t|
    t.string "address"
    t.text "brand_specialties"
    t.string "business_status"
    t.string "directions_url"
    t.string "editorial_summary"
    t.text "hours_json"
    t.float "lat", null: false
    t.float "lng", null: false
    t.string "maps_url"
    t.string "name", null: false
    t.boolean "open_now"
    t.string "phone"
    t.string "photo_ref"
    t.text "photos_json"
    t.integer "price_level"
    t.float "rating"
    t.integer "rating_count"
    t.text "reviews_json"
    t.text "services_json"
    t.string "shop_type", null: false
    t.string "vicinity"
    t.string "website"
    t.index ["shop_type"], name: "index_shops_on_shop_type"
  end

  create_table "source_coverages", force: :cascade do |t|
    t.string "country_code", null: false
    t.string "last_observed_at"
    t.integer "listing_count", default: 0
    t.string "region"
    t.string "source_key", null: false
    t.string "status", default: "configured"
    t.index ["source_key", "country_code", "region"], name: "index_source_coverages_unique", unique: true
    t.index ["source_key"], name: "index_source_coverages_on_source_key"
  end

  create_table "sources", id: :string, force: :cascade do |t|
    t.string "access_mode", default: "manual", null: false
    t.string "configured_at", null: false
    t.string "countries", default: "[]", null: false
    t.boolean "enabled", default: true, null: false
    t.string "last_success_at"
    t.string "name", null: false
    t.integer "refresh_interval_minutes"
  end
end
