# frozen_string_literal: true

module Feed
  extend ActiveSupport::Concern

  private

  def all_cars
    @all_cars ||= Car.feed.to_a
  end

  def filter_params
    params.permit(:q, :preset, :make, :transmission, :fuel, :body_type, :timeless,
                  :min_longevity, :max_price, :max_mileage, :lat, :lng, :max_dist_km, :saved_ids)
  end

  def apply_filter(cars, overrides = {})
    Core::Filter.apply(cars, filter_params.to_h.symbolize_keys.merge(overrides))
  end

  def apply_sort(cars)
    Core::Sort.sort_cars(cars, params[:sort] || "deal", params[:dir] || "asc")
  end

  def paginate(cars, per: 24)
    page = [ params[:page].to_i, 1 ].max
    offset = (page - 1) * per
    {
      records: cars.slice(offset, per) || [],
      page: page,
      per: per,
      total: cars.size,
      total_pages: (cars.size.to_f / per).ceil
    }
  end

  def sort_keys
    %w[deal longevity price value mileage year repair newest distance simplicity]
  end
end
