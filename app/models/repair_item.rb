# frozen_string_literal: true

class RepairItem < ApplicationRecord
  self.table_name = "repair_items"

  belongs_to :car, foreign_key: :car_id, primary_key: :id

  CATEGORIES = %w[engine brakes suspension electrical drivetrain exhaust body other].freeze
  DIFFICULTIES = %w[DIY shop].freeze
  TRENDS = %w[rising stable falling].freeze

  validates :category, inclusion: { in: CATEGORIES }
  validates :difficulty, inclusion: { in: DIFFICULTIES }, allow_nil: true
  validates :cost_trend, inclusion: { in: TRENDS }, allow_nil: true

  # source_urls is stored as JSON text — expose as array.
  def source_urls_list
    JSON.parse(source_urls.presence || "[]")
  rescue JSON::ParserError
    []
  end
end
