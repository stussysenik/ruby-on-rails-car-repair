# frozen_string_literal: true

module Core
  # Project ownership costs from the car's current mileage to a target km.
  # Deterministic pure function of (car, annual_km, target_km).
  # Port of src/core/projection.ts.
  class Projection
    Result = Struct.new(:annual_km, :target_km, :current_km, :km_remaining,
                        :years_to_target, :total_remaining_czk, :schedule,
                        :by_year, keyword_init: true)

    Item = Struct.new(:part, :category, :trigger_km, :cost_czk, :labor_hours,
                      :difficulty, :source_urls, :cost_trend,
                      :aftermarket_cost_czk, :used_cost_czk, :in_years, :year,
                      keyword_init: true)

    YearBucket = Struct.new(:year, :items, :year_total_czk, keyword_init: true)

    def self.to_target(car, annual_km = 15_000, target_km = 200_000)
      current = car.mileage_km
      schedule = []
      total = 0

      car.common_failures.each do |f|
        trigger = f.trigger_km
        next if trigger <= current
        next if trigger > target_km

        years_until = ((trigger - current).to_f / annual_km * 10).round / 10.0
        year_num = years_until.ceil
        schedule << Item.new(
          part: f.part,
          category: f.category,
          trigger_km: trigger,
          cost_czk: f.cost_czk,
          labor_hours: f.labor_hours,
          difficulty: f.difficulty || "shop",
          source_urls: f.source_urls_list,
          cost_trend: f.cost_trend,
          aftermarket_cost_czk: f.aftermarket_cost_czk,
          used_cost_czk: f.used_cost_czk,
          in_years: years_until,
          year: year_num,
        )
        total += f.cost_czk
      end

      total_years = [ 1, (([ target_km - current, 0 ].max).to_f / annual_km).ceil ].max
      by_year_map = (1..total_years).to_h { |y| [ y, YearBucket.new(year: y, items: [], year_total_czk: 0) ] }
      schedule.each do |s|
        by_year_map[s.year] ||= YearBucket.new(year: s.year, items: [], year_total_czk: 0)
        by_year_map[s.year].items << s
        by_year_map[s.year].year_total_czk += s.cost_czk
      end

      Result.new(
        annual_km: annual_km,
        target_km: target_km,
        current_km: current,
        km_remaining: [ target_km - current, 0 ].max,
        years_to_target: (([ target_km - current, 0 ].max).to_f / annual_km * 10).round / 10.0,
        total_remaining_czk: total,
        schedule: schedule,
        by_year: by_year_map.keys.sort.map { |k| by_year_map[k] },
      )
    end
  end
end
