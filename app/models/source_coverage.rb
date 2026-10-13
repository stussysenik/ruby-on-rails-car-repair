# frozen_string_literal: true

class SourceCoverage < ApplicationRecord
  belongs_to :source, foreign_key: :source_key, primary_key: :id, optional: true

  STATUSES = %w[configured active degraded disabled].freeze

  validates :status, inclusion: { in: STATUSES }
end
