class CreateRepairItems < ActiveRecord::Migration[8.1]
  def change
    create_table :repair_items do |t|
      t.string :car_id, null: false, index: true
      t.string :part, null: false
      t.string :category, null: false
      t.integer :trigger_km, null: false
      t.integer :cost_czk, null: false
      t.float :labor_hours
      t.string :difficulty
      t.text :source_urls
      t.string :cost_trend
      t.integer :aftermarket_cost_czk
      t.integer :used_cost_czk
      t.string :citation_notes
    end

    add_index :repair_items, [:car_id, :part], unique: true
  end
end
