# frozen_string_literal: true

class MarketplaceController < ApplicationController
  include Feed

  def index
    cars = apply_filter(all_cars)
    cars = apply_sort(cars)
    feed = paginate(cars, per: 24)

    @cars = feed[:records]
    @page = feed[:page]
    @total_pages = feed[:total_pages]
    @total = feed[:total]
    @facets = Core::Filter.facets(all_cars)
    @sort = params[:sort] || "deal"
    @dir = params[:dir] || "asc"
    @query = params[:q].to_s

    @currency = %w[CZK EUR USD GBP].include?(params[:currency]) ? params[:currency] : "CZK"
    @hot_deals = Core::Sort.sort_cars(all_cars, "deal").first(12)
    @shop_types = %w[all dealer repair parts]
    @shop_type = params[:shop_type].presence || "all"
    @shops = load_shops
  end

  private

  def load_shops
    scope = Shop.all
    scope = scope.by_type(params[:shop_type]) if params[:shop_type].present? && params[:shop_type] != "all"
    scope.first(24)
  end
end
