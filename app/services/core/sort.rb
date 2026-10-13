# frozen_string_literal: true

module Core
  # Sorting + deal scoring. Port of src/core/sort.ts.
  class Sort
    # Deal score: lower = better deal. Pure function of the car record.
    def self.deal_score(car)
      market = car.try(:price_vs_market_pct) || 0
      longevity = car.longevity_score || 50
      repair = car.avg_annual_repair_czk || 0
      dist = car.try(:distance_km)

      score = market - longevity / 10.0 + repair / 5000.0
      score += dist / 10.0 if dist
      (score * 100).round / 100.0
    end

    def self.sort_cars(cars, by = "deal", dir = "asc")
      arr = cars.dup
      multiplier = dir == "desc" ? -1 : 1
      arr.sort! { |a, b| comparator_for(by).call(a, b) * multiplier }
      arr
    end

    def self.value_score(car)
      return 0 if car.price_czk.to_i.zero?
      car.longevity_score.to_f / (car.price_czk / 100_000.0)
    end

    def self.comparator_for(by)
      case by
      when "deal"
        ->(a, b) { deal_score(a) <=> deal_score(b) }
      when "simplicity"
        ->(a, b) { Atomic.new(a).simplicity_score <=> Atomic.new(b).simplicity_score }
      when "value"
        ->(a, b) { value_score(a) <=> value_score(b) }
      when "newest"
        ->(a, b) { a.scraped_at.to_s <=> b.scraped_at.to_s }
      when "distance"
        ->(a, b) { (a.try(:distance_km) || Float::INFINITY) <=> (b.try(:distance_km) || Float::INFINITY) }
      when "price"
        ->(a, b) { a.price_czk <=> b.price_czk }
      when "longevity"
        ->(a, b) { a.longevity_score <=> b.longevity_score }
      when "repair"
        ->(a, b) { a.avg_annual_repair_czk <=> b.avg_annual_repair_czk }
      when "mileage"
        ->(a, b) { a.mileage_km <=> b.mileage_km }
      when "year"
        ->(a, b) { a.year <=> b.year }
      else
        ->(a, b) { a.longevity_score <=> b.longevity_score }
      end
    end

    private_class_method :comparator_for
  end
end
