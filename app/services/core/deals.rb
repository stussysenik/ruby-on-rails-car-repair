# frozen_string_literal: true

module Core
  # Deal rating / snipe assessment. Port of src/core/deals.ts.
  # Returns a hash with type / label / badge_class / summary.
  class Deals
    def self.rating(car)
      atomic = Atomic.new(car)
      market_pct = car.try(:price_vs_market_pct) || 0
      score = car.longevity_score || 50
      repairs = car.avg_annual_repair_czk || 15_000

      if market_pct <= -5 && score >= 80
        {
          type: "snipe",
          label: "SNIPE DEAL",
          badge_class: "tag--snipe",
          summary: "#{market_pct.abs}% under market with #{score} longevity score"
        }
      elsif atomic.is_fewest_parts
        {
          type: "primitive",
          label: "FEWEST PARTS",
          badge_class: "tag--primitive",
          summary: "Naturally aspirated with lifetime timing chain — zero turbo failure modes"
        }
      elsif score >= 88
        {
          type: "bulletproof",
          label: "BULLETPROOF",
          badge_class: "tag--timeless",
          summary: "Top-tier reliability engineering (#{score}/100)"
        }
      elsif repairs <= 9500
        {
          type: "frugal",
          label: "LOW UPKEEP",
          badge_class: "tag--success",
          summary: "Sub-10k Kc/yr maintenance cost"
        }
      elsif market_pct <= -5
        {
          type: "value",
          label: "UNDER MARKET",
          badge_class: "tag--accent",
          summary: "#{market_pct.abs}% below market average"
        }
      else
        {
          type: "standard",
          label: "VERIFIED",
          badge_class: "tag--neutral",
          summary: "Transparent deterministic valuation"
        }
      end
    end
  end
end
