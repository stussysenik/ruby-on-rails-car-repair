# frozen_string_literal: true

module Core
  # UI formatting helpers. Port of src/core/format.ts.
  class Format
    def self.number(n)
      n.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1 ').reverse
    end

    def self.time_ago(iso)
      return "just now" if iso.blank? || iso == "now"
      diff = Time.now - Time.parse(iso)
      mins = (diff / 60).floor
      return "#{[ mins, 1 ].max}m ago" if mins < 60
      return "#{(mins / 60).floor}h ago" if mins < 1440
      "#{(mins / 1440).floor}d ago"
    rescue ArgumentError
      "just now"
    end

    def self.score_color(score)
      return "var(--success)" if score >= 85
      return "var(--warning)" if score >= 70
      "var(--danger)"
    end

    def self.market_badge(pct)
      if pct > 5
        { cls: "badge--above", label: "+#{pct}%" }
      elsif pct < -5
        { cls: "badge--below", label: "#{pct}%" }
      else
        { cls: "badge--market", label: "market" }
      end
    end

    def self.next_urgency(car)
      car.common_failures.each do |f|
        next unless f.trigger_km > car.mileage_km
        km_left = f.trigger_km - car.mileage_km
        cls = km_left < 5000 ? "tag--danger" : (km_left < 15000 ? "tag--warning" : "")
        return { part: f.part, trigger_km: f.trigger_km, cls: cls }
      end
      nil
    end

    def self.score_ring(score)
      radius = 14
      circumference = 2 * Math::PI * radius
      offset = circumference - (score / 100.0) * circumference
      color = score_color(score)
      <<~SVG
        <svg viewBox="0 0 32 32" class="score-ring" role="img" aria-label="Longevity score #{score}">
          <circle class="score-ring__track" cx="16" cy="16" r="#{radius}"/>
          <circle class="score-ring__fill" cx="16" cy="16" r="#{radius}" stroke="#{color}" stroke-dasharray="#{circumference}" stroke-dashoffset="#{offset}"/>
          <text x="16" y="21" text-anchor="middle" class="score-ring__label">#{score}</text>
        </svg>
      SVG
    end
  end
end
