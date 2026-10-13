# frozen_string_literal: true

module Core
  # Geographic helpers. Port of the haversine in src/core/filter.ts.
  class Distance
    EARTH_RADIUS_KM = 6371.0

    def self.haversine_km(lat1, lon1, lat2, lon2)
      d_lat = to_rad(lat2 - lat1)
      d_lon = to_rad(lon2 - lon1)
      a = Math.sin(d_lat / 2)**2 +
          Math.cos(to_rad(lat1)) * Math.cos(to_rad(lat2)) * Math.sin(d_lon / 2)**2
      EARTH_RADIUS_KM * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
    end

    def self.to_rad(deg)
      deg * Math::PI / 180.0
    end

    private_class_method :to_rad
  end
end
