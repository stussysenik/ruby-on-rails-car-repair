class CreateSupportingTables < ActiveRecord::Migration[8.1]
  def change
    create_table :listing_media do |t|
      t.string :car_id, null: false, index: true
      t.string :source_key
      t.string :media_url, null: false
      t.string :media_type, default: "image"
      t.string :provenance, default: "advert"
      t.string :status, default: "unverified"
      t.string :license_note
      t.integer :position, default: 0
      t.string :fetched_at
    end

    add_index :listing_media, [:car_id, :media_url], unique: true

    create_table :sources, id: :string do |t|
      t.string :name, null: false
      t.string :access_mode, null: false, default: "manual"
      t.string :countries, null: false, default: "[]"
      t.integer :refresh_interval_minutes
      t.boolean :enabled, null: false, default: true
      t.string :configured_at, null: false
      t.string :last_success_at
    end

    create_table :listing_observations do |t|
      t.string :car_id, null: false, index: true
      t.string :source_key, null: false, index: true
      t.string :observed_at, null: false
      t.string :last_seen_at, null: false
      t.string :availability, null: false, default: "unknown"
      t.string :raw_ref
    end

    add_index :listing_observations, [:car_id, :source_key, :observed_at], unique: true, name: "index_observations_on_car_source_observed"

    create_table :source_coverages do |t|
      t.string :source_key, null: false, index: true
      t.string :country_code, null: false
      t.string :region
      t.integer :listing_count, default: 0
      t.string :last_observed_at
      t.string :status, default: "configured"
    end

    add_index :source_coverages, [:source_key, :country_code, :region], unique: true, name: "index_source_coverages_unique"

    create_table :market_stats do |t|
      t.string :make, null: false
      t.string :model, null: false
      t.integer :year, null: false
      t.integer :avg_price_czk
      t.integer :min_price_czk
      t.integer :max_price_czk
      t.integer :total_listings
      t.string :computed_at, null: false
    end

    add_index :market_stats, [:make, :model, :year], unique: true

    create_table :models, id: :string do |t|
      t.string :make, null: false
      t.string :model, null: false
      t.string :generation
      t.string :generation_code
      t.integer :year_start, null: false
      t.integer :year_end
      t.string :country_of_origin
      t.string :body_type
      t.string :platform
      t.integer :wheelbase_mm
      t.integer :weight_kg
      t.text :engines_json
      t.text :transmissions_json
      t.string :timing_system
      t.string :drivetrain
      t.string :induction_type
      t.text :known_issues_json
      t.string :image_url
      t.integer :longevity_baseline
      t.string :data_source, null: false
      t.string :data_confidence, default: "medium"
      t.string :notes
      t.timestamps
    end

    add_index :models, [:make, :model]

    create_table :model_repairs do |t|
      t.string :model_id, null: false, index: true
      t.string :part, null: false
      t.string :category, null: false
      t.integer :trigger_km, null: false
      t.integer :cost_czk, null: false
      t.float :labor_hours
      t.string :difficulty
      t.string :frequency
      t.string :cost_trend
      t.string :notes
      t.string :source
    end

    create_table :shops, id: :string do |t|
      t.string :name, null: false
      t.string :shop_type, null: false
      t.float :lat, null: false
      t.float :lng, null: false
      t.string :address
      t.string :vicinity
      t.string :phone
      t.string :website
      t.string :maps_url
      t.string :directions_url
      t.float :rating
      t.integer :rating_count
      t.integer :price_level
      t.string :business_status
      t.boolean :open_now
      t.text :hours_json
      t.string :photo_ref
      t.text :photos_json
      t.text :reviews_json
      t.string :editorial_summary
      t.text :brand_specialties
      t.text :services_json
    end

    add_index :shops, :shop_type
  end
end
