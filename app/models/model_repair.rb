# frozen_string_literal: true

class ModelRepair < ApplicationRecord
  belongs_to :model_record, foreign_key: :model_id, primary_key: :id, optional: true

  CATEGORIES = %w[engine brakes suspension electrical drivetrain exhaust body other].freeze

  validates :category, inclusion: { in: CATEGORIES }
end
