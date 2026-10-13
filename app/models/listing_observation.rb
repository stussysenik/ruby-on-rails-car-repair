# frozen_string_literal: true

class ListingObservation < ApplicationRecord
  belongs_to :car, foreign_key: :car_id, primary_key: :id
  belongs_to :source, foreign_key: :source_key, primary_key: :id, optional: true

  AVAILABILITIES = %w[available unavailable unknown].freeze

  validates :availability, inclusion: { in: AVAILABILITIES }
end
