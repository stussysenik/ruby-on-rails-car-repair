# frozen_string_literal: true

class Source < ApplicationRecord
  self.primary_key = "id"
  self.table_name = "sources"

  has_many :listing_observations, foreign_key: :source_key, primary_key: :id, dependent: :destroy
  has_many :source_coverages, foreign_key: :source_key, primary_key: :id, dependent: :destroy

  ACCESS_MODES = %w[open partner licensed manual].freeze

  validates :access_mode, inclusion: { in: ACCESS_MODES }

  def countries_list
    JSON.parse(countries.presence || "[]")
  rescue JSON::ParserError
    []
  end
end
