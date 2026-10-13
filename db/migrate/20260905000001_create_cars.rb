class CreateCars < ActiveRecord::Migration[8.1]
  def change
    create_table :cars, id: :string do |t|
      t.string :make, null: false
      t.string :model, null: false
      t.string :trim
      t.integer :year, null: false
      t.integer :mileage_km, null: false
      t.integer :price_czk, null: false
      t.string :fuel, null: false
      t.string :transmission, null: false
      t.string :body_type
      t.string :exterior_color
      t.string :image_url
      t.integer :longevity_score, null: false
      t.integer :avg_annual_repair_czk, null: false
      t.boolean :timeless, default: false
      t.string :timeless_note
      t.string :location_name
      t.string :scraped_at, null: false
      t.string :source_url
      t.string :source_name
      t.float :lat
      t.float :lng
    end

    add_index :cars, :make
    add_index :cars, :fuel
    add_index :cars, :transmission
    add_index :cars, :timeless
  end
end
