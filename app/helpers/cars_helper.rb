# frozen_string_literal: true

module CarsHelper
  def car_card_image(car)
    url = car.primary_image
    return "" unless url
    "background-image:url('#{escape_javascript(url)}')".html_safe
  end

  def deal_badge(car)
    @deal_cache ||= {}
    @deal_cache[car.id] ||= Core::Deals.rating(car)
  end

  def price_with_currency(car, currency)
    Core::Currency.convert_and_format(car.price_czk, currency)
  end

  def market_badge(car)
    Core::Format.market_badge(car.price_vs_market_pct)
  end

  def urgency_tag(car)
    Core::Format.next_urgency(car)
  end

  def score_ring(score)
    Core::Format.score_ring(score).html_safe
  end

  def fmt(n)
    Core::Format.number(n)
  end
end
