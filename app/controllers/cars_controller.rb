# frozen_string_literal: true

class CarsController < ApplicationController
  include Feed

  def index
    cars = apply_filter(all_cars)
    cars = apply_sort(cars)
    feed = paginate(cars)

    @cars = feed[:records]
    @page = feed[:page]
    @total_pages = feed[:total_pages]
    @total = feed[:total]
    @facets = Core::Filter.facets(all_cars)
    @presets = Core::Filter::PRESETS
    @sort = params[:sort] || "deal"
    @dir = params[:dir] || "asc"
    @query = params[:q].to_s
    @preset = params[:preset].to_s

    @top_deals = Core::Sort.sort_cars(all_cars, "deal").first(12)
  end

  def show
    @car = Car.feed.find { |c| c.id == params[:id] }
    return render_404 unless @car

    annual_km = (params[:annual_km] || 15_000).to_i
    @projection = Core::Projection.to_target(@car, annual_km, 200_000)
    @deal = Core::Deals.rating(@car)
    @atomic = Core::Atomic.new(@car)
    @similar = Core::Similarity.similar_cars(all_cars, @car.id, 4)
    @urgency = Core::Format.next_urgency(@car)
  end

  private

  def render_404
    render file: Rails.root.join("public/404.html"), status: :not_found, layout: false
  end
end
