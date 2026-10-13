# frozen_string_literal: true

class ListingMedium < ApplicationRecord
  self.table_name = "listing_media"

  belongs_to :car, foreign_key: :car_id, primary_key: :id
end
