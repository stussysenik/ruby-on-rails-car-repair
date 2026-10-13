# frozen_string_literal: true

module Core
  # Similarity scoring between vehicles. Port of src/core/similar.ts.
  class Similarity
    Result = Struct.new(:car, :score, :match_pct, :price_diff, :longevity_diff,
                        :breakdown, keyword_init: true)

    Breakdown = Struct.new(:cost_diff, :longevity, :transmission, :fuel,
                           :timing_chain, :price_tier, keyword_init: true)

    def self.similar_cars(cars, id, limit = 4)
      origin = cars.find { |c| c.id == id }
      return [] unless origin

      origin_atomic = Atomic.new(origin)
      scored = []

      cars.each do |c|
        next if c.id == id
        c_atomic = Atomic.new(c)

        cost_diff_val = (c.avg_annual_repair_czk.to_i - origin.avg_annual_repair_czk.to_i).abs
        long_diff = (c.longevity_score.to_i - origin.longevity_score.to_i).abs
        trans_match = c.transmission == origin.transmission ? 0 : 15
        fuel_match = c.fuel == origin.fuel ? 0 : 10
        chain_match = c_atomic.is_chain == origin_atomic.is_chain ? 0 : 10

        price_ratio = origin.price_czk.to_i.positive? ? (c.price_czk - origin.price_czk).abs.to_f / origin.price_czk : 1
        price_penalty = [ 50, (price_ratio * 40).round ].min

        distance_penalty = 0
        if origin.lat && origin.lng && c.lat && c.lng
          dist_km = Distance.haversine_km(origin.lat, origin.lng, c.lat, c.lng)
          distance_penalty = [ 20, (dist_km / 10).round ].min
        end

        score = (cost_diff_val / 500.0).round + (long_diff * 1.2).round +
                trans_match + fuel_match + chain_match + price_penalty + distance_penalty
        match_pct = [ [ 50, (100 - score / 2.0).round ].max, 99 ].min

        scored << Result.new(
          car: c,
          score: score,
          match_pct: match_pct,
          price_diff: c.price_czk - origin.price_czk,
          longevity_diff: c.longevity_score - origin.longevity_score,
          breakdown: Breakdown.new(
            cost_diff: (cost_diff_val / 500.0).round,
            longevity: (long_diff * 1.2).round,
            transmission: trans_match,
            fuel: fuel_match,
            timing_chain: chain_match,
            price_tier: price_penalty,
          ),
        )
      end

      scored.sort_by(&:score).first(limit)
    end
  end
end
