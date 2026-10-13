# frozen_string_literal: true

# Vehicle encyclopedia entry. Named `ModelRecord` to avoid clashing with
# ActiveSupport/Rails' own Model concepts; table is `models`.
class ModelRecord < ApplicationRecord
  self.table_name = "models"
  self.primary_key = "id"

  has_many :model_repairs, foreign_key: :model_id, dependent: :destroy

  scope :by_make, ->(make) { where(make: make) if make.present? }
  scope :ordered, -> { order(:make, :model, :year_start) }

  def engines_list
    JSON.parse(engines_json.presence || "[]")
  rescue JSON::ParserError
    []
  end

  def transmissions_list
    JSON.parse(transmissions_json.presence || "[]")
  rescue JSON::ParserError
    []
  end

  def known_issues_list
    JSON.parse(known_issues_json.presence || "[]")
  rescue JSON::ParserError
    []
  end
end
