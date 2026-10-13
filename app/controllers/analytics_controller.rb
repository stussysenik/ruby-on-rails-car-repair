# frozen_string_literal: true

class AnalyticsController < ApplicationController
  def index
    @total_cars = Car.count
    @total_models = ModelRecord.count
    @avg_price = Car.average(:price_czk).to_i
    @avg_longevity = Car.average(:longevity_score).to_i

    prices = Car.where("price_czk > 0").order(:price_czk).pluck(:price_czk)
    @percentiles = compute_percentiles(prices)

    @longevity_by_make = Car.group(:make).average(:longevity_score)
                           .transform_values { |v| v.to_i }
                           .sort_by { |_, v| -v }
    @fuel_distribution = Car.group(:fuel).count.sort_by { |_, v| -v }
    @transmission_distribution = Car.group(:transmission).count.sort_by { |_, v| -v }
    @year_distribution = Car.group(:year).order(:year).count
  end

  private

  def compute_percentiles(sorted)
    return {} if sorted.empty?
    n = sorted.size
    {
      p25: sorted[(n * 0.25).floor],
      p50: sorted[(n * 0.50).floor],
      p75: sorted[(n * 0.75).floor],
      p90: sorted[(n * 0.90).floor]
    }
  end
end
