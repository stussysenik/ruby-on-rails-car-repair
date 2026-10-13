# frozen_string_literal: true

module Core
  # Filtering + facets. Port of src/core/filter.ts.
  class Filter
    PRESETS = [
      { id: "", label: "All" },
      { id: "snipe", label: "Snipe deals" },
      { id: "bulletproof", label: "Bulletproof" },
      { id: "fewest_parts", label: "Fewest parts" },
      { id: "naturally_aspirated", label: "Naturally aspirated" },
      { id: "timing_chain", label: "Timing chain" },
      { id: "frugal", label: "Low upkeep" },
      { id: "low_mileage", label: "Low mileage" },
      { id: "timeless", label: "Timeless" },
      { id: "suv", label: "SUV" }
    ].freeze

    Facets = Struct.new(:makes, :transmissions, :fuels, :body_types,
                        :max_price, :min_longevity, :max_longevity, keyword_init: true)

    # params: hash with keys q, preset, make, transmission, fuel, body_type,
    # timeless, min_longevity, max_price, max_mileage, lat, lng, max_dist_km, saved_ids
    def self.apply(cars, params)
      p = normalize(params)
      cars.map { |c| enrich_distance(c, p) }
          .select { |c| match?(c, p) }
    end

    def self.facets(cars)
      Facets.new(
        makes: cars.map(&:make).uniq.sort,
        transmissions: cars.map(&:transmission).uniq,
        fuels: cars.map(&:fuel).uniq,
        body_types: cars.map { |c| c.body_type }.compact.uniq,
        max_price: cars.map(&:price_czk).max,
        min_longevity: cars.map(&:longevity_score).min,
        max_longevity: cars.map(&:longevity_score).max,
      )
    end

    def self.normalize(params)
      {
        q: (params[:q] || "").to_s,
        preset: params[:preset].to_s,
        makes: list_param(params[:make]),
        transmissions: list_param(params[:transmission]),
        fuels: params[:fuel].to_s.split(",").map(&:strip).reject(&:empty?),
        body_types: list_param(params[:body_type]),
        timeless: params[:timeless].to_s == "true",
        min_longevity: int_or(params[:min_longevity], 0),
        max_price: int_or(params[:max_price], Float::INFINITY),
        max_mileage: int_or(params[:max_mileage], Float::INFINITY),
        lat: float_or(params[:lat]),
        lng: float_or(params[:lng]),
        max_dist_km: float_or(params[:max_dist_km]),
        saved_ids: Array(params[:saved_ids])
      }
    end

    def self.list_param(val)
      val.to_s.split(",").map(&:strip).reject(&:empty?)
    end

    def self.int_or(val, default)
      return default if val.nil? || val.to_s.empty?
      Integer(val)
    rescue ArgumentError
      default
    end

    def self.float_or(val)
      return nil if val.nil? || val.to_s.empty?
      Float(val)
    rescue ArgumentError
      nil
    end

    def self.enrich_distance(car, p)
      if p[:lat] && p[:lng] && car.lat && car.lng
        dist = (Distance.haversine_km(p[:lat], p[:lng], car.lat, car.lng) * 10).round / 10.0
        car.define_singleton_method(:distance_km) { dist }
      end
      car
    end

    def self.match?(car, p)
      return false if (car.longevity_score || 0) < p[:min_longevity]
      return false if car.price_czk > p[:max_price]
      return false if car.mileage_km > p[:max_mileage]

      if p[:saved_ids]&.any? && !p[:saved_ids].include?(car.id)
        return false
      end

      atomic = Atomic.new(car)

      case p[:preset]
      when "fewest_parts" then return false unless atomic.is_fewest_parts
      when "naturally_aspirated" then return false unless atomic.is_na
      when "timing_chain" then return false unless atomic.is_chain
      when "snipe"
        m = car.price_vs_market_pct.to_i
        s = car.longevity_score.to_i
        return false unless m <= -4 && s >= 75
      when "bulletproof" then return false if car.longevity_score.to_i < 88
      when "frugal" then return false if car.avg_annual_repair_czk.to_i > 10_000
      when "suv" then return false unless (car.body_type || "").downcase == "suv"
      when "timeless" then return false unless car.timeless
      when "low_mileage" then return false if car.mileage_km.to_i > 110_000
      end

      if p[:q].present?
        haystack = [ car.make, car.model, car.try(:trim).to_s, car.try(:timeless_note).to_s,
                    car.body_type.to_s, atomic.engine, car.try(:location_name).to_s ].join(" ")
        return false if Search.fuzzy_match(p[:q], haystack).zero?
      end

      return false if p[:makes].any? && !p[:makes].include?(car.make)
      return false if p[:transmissions].any? && !p[:transmissions].include?(car.transmission)
      return false if p[:fuels].any? && !p[:fuels].include?(car.fuel)
      return false if p[:body_types].any? && !p[:body_types].include?(car.body_type.to_s)
      return false if p[:timeless] && !car.timeless
      if p[:max_dist_km] && car.try(:distance_km)
        return false if car.distance_km > p[:max_dist_km]
      end

      true
    end

    private_class_method :normalize, :list_param, :int_or, :float_or, :enrich_distance
  end
end
