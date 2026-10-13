# frozen_string_literal: true

class MarketStat < ApplicationRecord
  validates :make, :model, :year, presence: true
end
